{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_KYC_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__party_kyc, the single source_model of sat_party_kyc_op.
{%- set sources = [
    {
        'model': 'stage_kyc__bjaz_t_ckyc_personal_dtls',
        'alias': 't0',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'acc_type', 'tgt': 'kyctype', 'cast': None},
            {'expr': 'num_identity', 'tgt': 'ovdsubmittedcount', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_rel_persion_dtls',
        'alias': 't1',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dec_date', 'tgt': 'kyc_completion_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_REL_PERSION_DTLS'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_search',
        'alias': 't2',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'ckyc_number', 'tgt': 'ckyc_number', 'cast': None},
            {'expr': 'ckyc_status', 'tgt': 'ckyc_registration_status', 'cast': None},
            {'expr': 'ckyc_kyc_date', 'tgt': 'kyc_completion_date', 'cast': None},
            {'expr': 'ckyc_update_date', 'tgt': 'lastkycreviewdate', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_SEARCH'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_details',
        'alias': 't3',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'kyc_date', 'tgt': 'kyc_completion_date', 'cast': None},
            {'expr': 'kyc_status', 'tgt': 'kyc_status', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_DETAILS'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_incoming',
        'alias': 't4',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'kyc_mode', 'tgt': 'kycmode', 'cast': None},
            {'expr': 'kyc_type', 'tgt': 'kyctype', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_INCOMING'
    }
] -%}
{%- set output_columns = ['ckyc_number', 'ckyc_registration_status', 'kyc_completion_date', 'kycmode', 'kyc_status', 'kyctype', 'lastkycreviewdate', 'ovdsubmittedcount'] -%}
{%- set coalesce_rules = {
    'ckyc_number': ['t2'],
    'ckyc_registration_status': ['t2'],
    'kyc_completion_date': ['t1', 't2', 't3'],
    'kycmode': ['t4'],
    'kyc_status': ['t3'],
    'kyctype': ['t0', 't4'],
    'lastkycreviewdate': ['t2'],
    'ovdsubmittedcount': ['t0']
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
