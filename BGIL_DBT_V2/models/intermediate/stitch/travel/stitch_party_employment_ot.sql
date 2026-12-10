{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_EMPLOYMENT_OT (Opus Travel), PARTY grain.
-- Same shape as the old stitch_incremental views in BGIL_DBT (sources / output_columns / coalesce_rules),
-- written as plain SQL here: no custom macro and no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source
--     every run, so a full refresh and an incremental run give the same result;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed
--     = top priority). A null in an earlier source falls to the next; if the top source later gets
--     a value, it takes over;
--   * record_source = source TABLE NAME(S) only (no system/LOB prefix) of the sources that have a row
--     for the key; load_datetime = max of
--     their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__party_employment (hash key + hashdiff), the single source_model of sat_party_employment_opus_trv.
-- Old opus_travel had no stitch (sat_multi_source over 2 payer stg2s); priority = that source order.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't0',
        'key_column': 'premiumpayerid',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'employmentstatus', 'tgt': 'employment_status'}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_log_table',
        'alias': 't1',
        'key_column': 'premiumpayerid',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'designation', 'tgt': 'designation'},
            {'src': 'empstatus', 'tgt': 'employment_status'}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_LOG_TABLE'
    }
] -%}
{%- set output_columns = ['designation', 'employment_status'] -%}
{%- set coalesce_rules = {
    'designation':       ['t1'],
    'employment_status': ['t0', 't1']
} %}

with
{%- for src in sources %}
{{ src.alias }} as (
    select
        {{ src.key_column }} as parent_bk,
        {%- for col in src.columns %}
        nullif(trim(to_varchar({{ col.src }})), '') as {{ col.tgt }},
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
    where {{ src.key_column }} is not null
    qualify row_number() over (partition by {{ src.key_column }} order by {{ src.ldts_column }} desc) = 1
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
