{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_HEADER_OT (Opus Travel), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__policy_header, the single source_model of sat_policy_header_ot.
{%- set sources = [
    {
        'model': 'stg_ot__ba_trv_data_policy_dtls',
        'alias': 't0',
        'key_expr': 'trv_data_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'cover_note_date', 'tgt': 'cover_note_date', 'cast': None},
            {'expr': 'cover_note_no', 'tgt': 'cover_note_reference', 'cast': None},
            {'expr': 'policy_date', 'tgt': 'issue_date', 'cast': None},
            {'expr': 'cft_mst_policy_ref', 'tgt': 'master_policy_reference', 'cast': None},
            {'expr': 'no_of_family_members', 'tgt': 'number_of_lives_covered', 'cast': None},
            {'expr': 'policy_ref', 'tgt': 'policy_number', 'cast': None},
            {'expr': 'term_end_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'term_start_date', 'tgt': 'risk_inception_date', 'cast': None},
            {'expr': 'rural_flag', 'tgt': 'rural_sector_policy_indicator', 'cast': None}
        ],
        'source_tag': 'BA_TRV_DATA_POLICY_DTLS'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't1',
        'key_expr': 'policy_ref',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'nooffamilymembers', 'tgt': 'number_of_lives_covered', 'cast': None},
            {'expr': 'ruralflag', 'tgt': 'rural_sector_policy_indicator', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_log_table',
        'alias': 't2',
        'key_expr': 'policynumber',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'covernotedate', 'tgt': 'cover_note_date', 'cast': None},
            {'expr': 'covernoteno', 'tgt': 'cover_note_reference', 'cast': None},
            {'expr': 'policyissuedate', 'tgt': 'issue_date', 'cast': None},
            {'expr': 'pmasterpolicynumber', 'tgt': 'master_policy_reference', 'cast': None},
            {'expr': 'todate', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'startdate', 'tgt': 'risk_inception_date', 'cast': None},
            {'expr': 'ruralflag', 'tgt': 'rural_sector_policy_indicator', 'cast': None},
            {'expr': 'suminsured', 'tgt': 'sum_insured_total', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_LOG_TABLE'
    },
    {
        'model': 'stg_ot__bjaz_trv_rider_dtls',
        'alias': 't3',
        'key_expr': 'trv_data_no',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'no_members', 'tgt': 'number_of_lives_covered', 'cast': None},
            {'expr': 'p_policy_type', 'tgt': 'policy_type', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_RIDER_DTLS'
    }
] -%}
{%- set output_columns = ['cover_note_date', 'cover_note_reference', 'issue_date', 'master_policy_reference', 'number_of_lives_covered', 'policy_number', 'policy_type', 'risk_expiry_date', 'risk_inception_date', 'rural_sector_policy_indicator', 'sum_insured_total'] -%}
{%- set coalesce_rules = {
    'cover_note_date': ['t0', 't2'],
    'cover_note_reference': ['t0', 't2'],
    'issue_date': ['t0', 't2'],
    'master_policy_reference': ['t0', 't2'],
    'number_of_lives_covered': ['t0', 't1', 't3'],
    'policy_number': ['t0'],
    'policy_type': ['t3'],
    'risk_expiry_date': ['t0', 't2'],
    'risk_inception_date': ['t0', 't2'],
    'rural_sector_policy_indicator': ['t0', 't1', 't2'],
    'sum_insured_total': ['t2']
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
