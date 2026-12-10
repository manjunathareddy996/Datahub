{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for LNK_ROLE_PROVIDER_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__lnk_role_provider, the single source_model of sat_lnk_role_provider_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_hm_hospital_master',
        'alias': 't0',
        'key_expr': 'hosid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'date_of_sup', 'tgt': 'empanelment_date', 'cast': None},
            {'expr': 'hos_status', 'tgt': 'network_indicator', 'cast': None},
            {'expr': 'preferred_flag', 'tgt': 'preferred_provider_indicator', 'cast': None},
            {'expr': 'hosp_type', 'tgt': 'provider_type', 'cast': None},
            {'expr': 'hosp_speciality', 'tgt': 'specialisation', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_HOSPITAL_MASTER'
    },
    {
        'model': 'stg_op__clm_suppliers',
        'alias': 't1',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'eff_date', 'tgt': 'empanelment_date', 'cast': None},
            {'expr': 'supp_status', 'tgt': 'empanelment_status', 'cast': None},
            {'expr': 'supp_type', 'tgt': 'provider_type', 'cast': None},
            {'expr': 'exp_date', 'tgt': 're_empanelment_due_date', 'cast': None},
            {'expr': 'supp_id', 'tgt': 'supplier_id', 'cast': None}
        ],
        'source_tag': 'CLM_SUPPLIERS'
    }
] -%}
{%- set output_columns = ['empanelment_date', 'empanelment_status', 'network_indicator', 'preferred_provider_indicator', 'provider_type', 're_empanelment_due_date', 'specialisation', 'supplier_id'] -%}
{%- set coalesce_rules = {
    'empanelment_date': ['t0', 't1'],
    'empanelment_status': ['t1'],
    'network_indicator': ['t0'],
    'preferred_provider_indicator': ['t0'],
    'provider_type': ['t0', 't1'],
    're_empanelment_due_date': ['t1'],
    'specialisation': ['t0'],
    'supplier_id': ['t1']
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
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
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
