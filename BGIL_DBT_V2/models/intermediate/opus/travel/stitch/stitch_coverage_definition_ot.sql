{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COVERAGE_DEFINITION_OT (Opus Travel), COVERAGE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__coverage_definition, the single source_model of sat_coverage_definition_ot.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_plan',
        'alias': 't0',
        'key_expr': 'cover_code',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'cover_desc', 'tgt': 'coverage_description', 'cast': None},
            {'expr': 'type_of_claim', 'tgt': 'peril_covered', 'cast': None},
            {'expr': 'eff_date', 'tgt': 'effective_date', 'cast': None},
            {'expr': 'sequence_covers', 'tgt': 'coverage_sequence', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_PLAN'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_dtls',
        'alias': 't1',
        'key_expr': 'rider_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'rider_name', 'tgt': 'coverage_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_DTLS'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't2',
        'key_expr': "policy_ref || '|' || 'TRV_ACC_HOSP_EXP'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'acchospexp', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't3',
        'key_expr': "policy_ref || '|' || 'TRV_ADVENTURE_SPORT'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'adventuresportbenefit', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't4',
        'key_expr': "policy_ref || '|' || 'TRV_BOUNCED_HOTEL'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'bouncedhotel', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't5',
        'key_expr': "policy_ref || '|' || 'TRV_COMPASSIONATE_VISIT'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'compvisitfamilymember', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't6',
        'key_expr': "policy_ref || '|' || 'TRV_BAGGAGE_DELAY'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'delayofcheckedbaggage', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't7',
        'key_expr': "policy_ref || '|' || 'TRV_EMER_HOTEL_EXT'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'emergencyhotelextension', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't8',
        'key_expr': "policy_ref || '|' || 'TRV_EMER_MED_EVAC'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'emermedicalevac', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't9',
        'key_expr': "policy_ref || '|' || 'TRV_HOME_BURGLARY'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'homeburglaryinsurance', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't10',
        'key_expr': "policy_ref || '|' || 'TRV_HOSP_DAILY_ALLOW'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'hospdailyallow', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't11',
        'key_expr': "policy_ref || '|' || 'TRV_BAGGAGE_LOSS'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'lossofbaggage', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't12',
        'key_expr': "policy_ref || '|' || 'TRV_CHECKED_BAGGAGE_LOSS'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'lossofcheckedbaggage', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't13',
        'key_expr': "policy_ref || '|' || 'TRV_MISSED_CONNECTION'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'missedconnection', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't14',
        'key_expr': "policy_ref || '|' || 'TRV_PERSONAL_LIABILITY'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'personalliability', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't15',
        'key_expr': "policy_ref || '|' || 'TRV_REPAT_REMAINS'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'repatonofremains', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't16',
        'key_expr': "policy_ref || '|' || 'TRV_TRIP_CANCEL'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'tripcancellation', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't17',
        'key_expr': "policy_ref || '|' || 'TRV_TRIP_CURTAILMENT'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'tripcurtailment', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't18',
        'key_expr': "policy_ref || '|' || 'TRV_TRIP_DELAY'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'tripdelaybyscheduledaircraft', 'tgt': 'free_cover_limit', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    }
] -%}
{%- set output_columns = ['coverage_description', 'coverage_name', 'free_cover_limit', 'peril_covered', 'coverage_sequence', 'effective_date'] -%}
{%- set coalesce_rules = {
    'coverage_description': ['t0'],
    'coverage_name': ['t1'],
    'free_cover_limit': ['t2', 't3', 't4', 't5', 't6', 't7', 't8', 't9', 't10', 't11', 't12', 't13', 't14', 't15', 't16', 't17', 't18'],
    'peril_covered': ['t0'],
    'coverage_sequence': ['t0'],
    'effective_date': ['t0']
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
