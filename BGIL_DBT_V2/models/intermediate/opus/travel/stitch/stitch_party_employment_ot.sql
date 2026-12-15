{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_EMPLOYMENT_OT (Opus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__party_employment, the single source_model of sat_party_employment_ot.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't0',
        'key_expr': 'premiumpayerid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'employmentstatus', 'tgt': 'employment_status', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_log_table',
        'alias': 't1',
        'key_expr': 'premiumpayerid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'designation', 'tgt': 'designation', 'cast': None},
            {'expr': 'empstatus', 'tgt': 'employment_status', 'cast': None},
            {'expr': 'empno', 'tgt': 'employee_number', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_LOG_TABLE'
    },
    {
        'model': 'stg_ot__ba_trv_data_policy_dtls',
        'alias': 't2',
        'key_expr': 'payer_part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'cft_emp_no', 'tgt': 'employee_number', 'cast': None}
        ],
        'source_tag': 'BA_TRV_DATA_POLICY_DTLS'
    }
] -%}
{%- set output_columns = ['designation', 'employment_status', 'employee_number'] -%}
{%- set coalesce_rules = {
    'designation': ['t1'],
    'employment_status': ['t0', 't1'],
    'employee_number': ['t1', 't2']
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
