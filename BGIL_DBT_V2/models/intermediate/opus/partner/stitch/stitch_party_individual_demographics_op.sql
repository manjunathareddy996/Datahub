{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_INDIVIDUAL_DEMOGRAPHICS_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__party_individual_demographics, the single source_model of sat_party_individual_demographics_op.
{%- set sources = [
    {
        'model': 'stg_op__azbj_partner_extn',
        'alias': 't0',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'family_monthly_income', 'tgt': 'annual_household_income', 'cast': None},
            {'expr': 'education', 'tgt': 'educational_qualification', 'cast': None},
            {'expr': 'father_name', 'tgt': 'father_name', 'cast': None},
            {'expr': 'no_of_children', 'tgt': 'number_of_children', 'cast': None},
            {'expr': 'occupation_desc_gen', 'tgt': 'occupation_description', 'cast': None},
            {'expr': 'spouse_name', 'tgt': 'spouse_name', 'cast': None}
        ],
        'source_tag': 'AZBJ_PARTNER_EXTN'
    },
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't1',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'gross_income', 'tgt': 'annual_income', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't2',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'monthly_income', 'tgt': 'annual_income', 'cast': None},
            {'expr': 'member_occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hc_part_extn',
        'alias': 't3',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_HC_PART_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't4',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'gross_income', 'tgt': 'annual_income', 'cast': None},
            {'expr': 'designation', 'tgt': 'designation', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_sh_mem_dtls_extn',
        'alias': 't5',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'gross_income', 'tgt': 'annual_income', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_SH_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't6',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'member_occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__cp_partners',
        'alias': 't7',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'marital_status', 'tgt': 'marital_status', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'CP_PARTNERS'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_personal_dtls',
        'alias': 't8',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'father_fullname', 'tgt': 'father_name', 'cast': None},
            {'expr': 'marital_status', 'tgt': 'marital_status', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_ocr',
        'alias': 't9',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'father', 'tgt': 'father_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_OCR'
    }
] -%}
{%- set output_columns = ['annual_household_income', 'annual_income', 'designation', 'educational_qualification', 'father_name', 'marital_status', 'number_of_children', 'occupationcode', 'occupation_description', 'spouse_name'] -%}
{%- set coalesce_rules = {
    'annual_household_income': ['t0'],
    'annual_income': ['t1', 't2', 't4', 't5'],
    'designation': ['t4'],
    'educational_qualification': ['t0'],
    'father_name': ['t0', 't8', 't9'],
    'marital_status': ['t7', 't8'],
    'number_of_children': ['t0'],
    'occupationcode': ['t1', 't2', 't3', 't4', 't5', 't6', 't7', 't8'],
    'occupation_description': ['t0'],
    'spouse_name': ['t0']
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
