{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_PREMIUM_SUMMARY_OP (Opus Partner), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__policy_premium_summary, the single source_model of sat_policy_premium_summary_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_t_kyc_incoming',
        'alias': 't0',
        'key_expr': "case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'premium_amount', 'tgt': 'gross_premium', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_INCOMING'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_ocr',
        'alias': 't1',
        'key_expr': "case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'premium_amount', 'tgt': 'gross_premium', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_OCR'
    }
] -%}
{%- set output_columns = ['gross_premium'] -%}
{%- set coalesce_rules = {
    'gross_premium': ['t0', 't1']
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
