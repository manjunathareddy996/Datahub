{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_HEADER_OP (Opus Partner), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__policy_header, the single source_model of sat_policy_header_op.
{%- set sources = [
    {
        'model': 'stg_op__azbj_partner_extn',
        'alias': 't0',
        'key_expr': 'existing_policy_pid',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'policy_ref', 'tgt': 'policy_reference_number', 'cast': None}
        ],
        'source_tag': 'AZBJ_PARTNER_EXTN'
    },
    {
        'model': 'stg_op__bjaz_ctngy_gc_mem_data',
        'alias': 't1',
        'key_expr': 'policy_ref',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'master_policy_ref', 'tgt': 'master_policy_reference', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_GC_MEM_DATA'
    },
    {
        'model': 'stg_op__bjaz_ctngy_pa_mem_dtls',
        'alias': 't2',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'member_risk_expiry_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'member_risk_inception_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_PA_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't3',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'policy_ref', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'expiry_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'effetive_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't4',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'to_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'from_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hc_part_extn',
        'alias': 't5',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'inception_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_HC_PART_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't6',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'policy_ref', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'term_end_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'term_start_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_pa_detl_extn',
        'alias': 't7',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'inception_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_PA_DETL_EXTN'
    },
    {
        'model': 'stg_op__bjaz_sh_mem_dtls_extn',
        'alias': 't8',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'policy_ref', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'period_of_insurance', 'tgt': 'policy_term', 'cast': None},
            {'expr': 'expiry_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'effetive_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_SH_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't9',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'to_date', 'tgt': 'risk_expiry_date', 'cast': None},
            {'expr': 'from_date', 'tgt': 'risk_inception_date', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    }
] -%}
{%- set output_columns = ['master_policy_reference', 'policy_reference_number', 'policy_term', 'risk_expiry_date', 'risk_inception_date'] -%}
{%- set coalesce_rules = {
    'master_policy_reference': ['t1'],
    'policy_reference_number': ['t0', 't3', 't6', 't8'],
    'policy_term': ['t8'],
    'risk_expiry_date': ['t2', 't3', 't4', 't6', 't8', 't9'],
    'risk_inception_date': ['t2', 't3', 't4', 't5', 't6', 't7', 't8', 't9']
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
