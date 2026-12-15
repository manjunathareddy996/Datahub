{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_COVERAGE_RATING_OT (Opus Travel), COVERAGE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__aug_coverage_rating, the single source_model of sat_aug_coverage_rating_ot.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_rider_rate_mast',
        'alias': 't0',
        'key_expr': 'rider_seq_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'nb_prm_excluding_st', 'tgt': 'new_business_premium_excluding_st', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_RATE_MAST'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_rate_mast',
        'alias': 't1',
        'key_expr': 'rider_seq_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'extn_prm_excluding_st', 'tgt': 'extension_premium_excluding_st', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_RATE_MAST'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_rate_mast',
        'alias': 't2',
        'key_expr': 'rider_seq_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'min_extn_prm', 'tgt': 'minimum_extension_premium', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_RATE_MAST'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_rate_mast',
        'alias': 't3',
        'key_expr': 'rider_seq_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'min_nb_prm', 'tgt': 'minimum_new_business_premium', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_RATE_MAST'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_dtls',
        'alias': 't4',
        'key_expr': 'rider_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'rider_premium', 'tgt': 'rider_premium', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_DTLS'
    }
] -%}
{%- set output_columns = ['extension_premium_excluding_st', 'minimum_extension_premium', 'minimum_new_business_premium', 'new_business_premium_excluding_st', 'rider_premium'] -%}
{%- set coalesce_rules = {
    'extension_premium_excluding_st': ['t1'],
    'minimum_extension_premium': ['t2'],
    'minimum_new_business_premium': ['t3'],
    'new_business_premium_excluding_st': ['t0'],
    'rider_premium': ['t4']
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
