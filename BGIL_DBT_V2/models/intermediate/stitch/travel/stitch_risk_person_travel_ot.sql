{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_TRAVEL_OT (Opus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__risk_person_travel, the single source_model of sat_risk_person_travel_ot.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't0',
        'key_expr': 'policy_ref',
        'ldts_column': 'inc_job_updated_at',
        'columns': [

        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__ba_trv_data_policy_dtls',
        'alias': 't1',
        'key_expr': 'policy_ref',
        'ldts_column': 'inc_job_updated_at',
        'columns': [

        ],
        'source_tag': 'BA_TRV_DATA_POLICY_DTLS'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_log_table',
        'alias': 't2',
        'key_expr': 'policynumber',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'destination', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'pareaplan', 'tgt': 'geographical_zone', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_LOG_TABLE'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't3',
        'key_expr': "policy_ref || '|member1'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'altitude', 'tgt': 'altitude_limit', 'cast': None},
            {'expr': 'modeoftransport', 'tgt': 'mode_of_transport', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't4',
        'key_expr': "policy_ref || '|member2'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'altitude', 'tgt': 'altitude_limit', 'cast': None},
            {'expr': 'modeoftransport', 'tgt': 'mode_of_transport', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't5',
        'key_expr': "policy_ref || '|member3'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'altitude', 'tgt': 'altitude_limit', 'cast': None},
            {'expr': 'modeoftransport', 'tgt': 'mode_of_transport', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't6',
        'key_expr': "policy_ref || '|member4'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'altitude', 'tgt': 'altitude_limit', 'cast': None},
            {'expr': 'modeoftransport', 'tgt': 'mode_of_transport', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't7',
        'key_expr': "policy_ref || '|member5'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'altitude', 'tgt': 'altitude_limit', 'cast': None},
            {'expr': 'modeoftransport', 'tgt': 'mode_of_transport', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    }
] -%}
{%- set output_columns = ['destination_country', 'geographical_zone', 'altitude_limit', 'mode_of_transport'] -%}
{%- set coalesce_rules = {
    'destination_country': ['t2'],
    'geographical_zone': ['t2'],
    'altitude_limit': ['t3', 't4', 't5', 't6', 't7'],
    'mode_of_transport': ['t3', 't4', 't5', 't6', 't7']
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
    cast(null as varchar) as passport_number,
    cast(null as varchar) as trip_duration,
    cast(null as varchar) as trip_end_date,
    cast(null as varchar) as trip_start_date,
    cast(null as varchar) as trip_type,
    cast(null as varchar) as visa_type,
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
