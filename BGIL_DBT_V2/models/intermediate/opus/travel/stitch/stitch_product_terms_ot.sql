{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PRODUCT_TERMS_OT (Opus Travel), PRODUCT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__product_terms, the single source_model of sat_product_terms_ot.
{%- set sources = [
    {
        'model': 'stg_ot__ba_trv_plan_mst',
        'alias': 't0',
        'key_expr': 'plan_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'family_plan_yn', 'tgt': 'family_definition', 'cast': None},
            {'expr': 'area_code_nos', 'tgt': 'geography_restriction', 'cast': None},
            {'expr': 'plan_max_age_to', 'tgt': 'maximum_entry_age', 'cast': None},
            {'expr': 'plan_max_days', 'tgt': 'maximum_policy_term', 'cast': None},
            {'expr': 'plan_min_age_from', 'tgt': 'minimum_entry_age', 'cast': None},
            {'expr': 'plan_min_days', 'tgt': 'minimum_policy_term', 'cast': None},
            {'expr': 'multi_year_yn', 'tgt': 'multi_year_indicator', 'cast': None},
            {'expr': 'age_bypass_yn', 'tgt': 'age_eligibility_bypass_indicator', 'cast': None},
            {'expr': 'cft_yn', 'tgt': 'cft_eligible_indicator', 'cast': None}
        ],
        'source_tag': 'BA_TRV_PLAN_MST'
    },
    {
        'model': 'stg_ot__bjaz_trv_plan',
        'alias': 't1',
        'key_expr': 'plan_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'max_days', 'tgt': 'maximum_policy_term', 'cast': None},
            {'expr': 'area', 'tgt': 'plan_geographical_zone', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_PLAN'
    },
    {
        'model': 'stg_ot__bjaz_trv_rate_master',
        'alias': 't2',
        'key_expr': 'plan',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'cft_yn', 'tgt': 'cft_eligible_indicator', 'cast': None},
            {'expr': 'area', 'tgt': 'plan_geographical_zone', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RATE_MASTER'
    }
] -%}
{%- set output_columns = ['family_definition', 'geography_restriction', 'maximum_entry_age', 'maximum_policy_term', 'minimum_entry_age', 'minimum_policy_term', 'age_eligibility_bypass_indicator', 'cft_eligible_indicator', 'multi_year_indicator', 'plan_geographical_zone'] -%}
{%- set coalesce_rules = {
    'family_definition': ['t0'],
    'geography_restriction': ['t0'],
    'maximum_entry_age': ['t0'],
    'maximum_policy_term': ['t0', 't1'],
    'minimum_entry_age': ['t0'],
    'minimum_policy_term': ['t0'],
    'age_eligibility_bypass_indicator': ['t0'],
    'cft_eligible_indicator': ['t0', 't2'],
    'multi_year_indicator': ['t0'],
    'plan_geographical_zone': ['t1', 't2']
} %}
with
{%- for src in sources %}
{{ src.alias }}_raw as (
    select
        {{ src.key_expr }} as parent_bk,
        {%- for col in src.columns %}
        {%- if col.cast %}
        nullif(trim(to_varchar({{ col.expr }})), '')::{{ col.cast }} as {{ col.tgt }},
        {%- else %}
        nullif(trim(to_varchar({{ col.expr }})), '') as {{ col.tgt }},
        {%- endif %}
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
),
{{ src.alias }} as (
    select * from {{ src.alias }}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc{% if src.columns %}, hash({% for col in src.columns %}{{ col.tgt }}{% if not loop.last %}, {% endif %}{% endfor %}) desc{% endif %}) = 1
),
{%- endfor %}
all_keys as (
    {%- for src in sources %}
    select parent_bk from {{ src.alias }}
    {%- if not loop.last %}
    union
    {%- endif %}
    {%- endfor %}
)
select
    ak.parent_bk,
    {%- for col in output_columns %}
    {%- if coalesce_rules[col] | length == 1 %}
    {{ coalesce_rules[col][0] }}.{{ col }} as {{ col }},
    {%- else %}
    coalesce({% for a in coalesce_rules[col] %}{{ a }}.{{ col }}{% if not loop.last %}, {% endif %}{% endfor %}) as {{ col }},
    {%- endif %}
    {%- endfor %}
    array_to_string(array_construct_compact(
        {%- for src in sources %}
        case when {{ src.alias }}.parent_bk is not null then '{{ src.source_tag }}' end{% if not loop.last %},{% endif %}
        {%- endfor %}
    ), ', ') as record_source,
    greatest_ignore_nulls({% for src in sources %}{{ src.alias }}.ldts{% if not loop.last %}, {% endif %}{% endfor %}) as load_datetime
from all_keys ak
{%- for src in sources %}
left join {{ src.alias }} on {{ src.alias }}.parent_bk = ak.parent_bk
{%- endfor %}
