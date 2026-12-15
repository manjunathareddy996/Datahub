{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTITY_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__party_identity, the single source_model of sat_party_identity_op.
{%- set sources = [
    {
        'model': 'stg_op__azbj_partner_extn',
        'alias': 't0',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'status', 'tgt': 'party_status', 'cast': None},
            {'expr': 'place_of_birth', 'tgt': 'placeofbirth', 'cast': None}
        ],
        'source_tag': 'AZBJ_PARTNER_EXTN'
    },
    {
        'model': 'stg_op__ba_hcp_dt_mem',
        'alias': 't1',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BA_HCP_DT_MEM'
    },
    {
        'model': 'stg_op__bjaz_clm_supp_extn',
        'alias': 't2',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'owners_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'owners_sur_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'owners_middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'owners_full_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'mfg_co_name', 'tgt': 'party_legal_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_CLM_SUPP_EXTN'
    },
    {
        'model': 'stg_op__bjaz_ctngy_ff_dtls_extn',
        'alias': 't3',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_FF_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_ctngy_gc_mem_data',
        'alias': 't4',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_GC_MEM_DATA'
    },
    {
        'model': 'stg_op__bjaz_ctngy_pa_mem_dtls',
        'alias': 't5',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'last_name', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_CTNGY_PA_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't6',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'status', 'tgt': 'party_status', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't7',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'insured_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'company_name', 'tgt': 'party_legal_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hc_part_extn',
        'alias': 't8',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'sex', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'status', 'tgt': 'party_status', 'cast': None}
        ],
        'source_tag': 'BJAZ_HC_PART_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hlt_ensure_mem_dtls',
        'alias': 't9',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_HLT_ENSURE_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hm_hospital_master',
        'alias': 't10',
        'key_expr': 'hosid',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'benname', 'tgt': 'party_display_name', 'cast': None},
            {'expr': 'hospital_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_HOSPITAL_MASTER'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't11',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_intermediary',
        'alias': 't12',
        'key_expr': 'intermediary_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'intermediary_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_INTERMEDIARY'
    },
    {
        'model': 'stg_op__bjaz_pa_detl_extn',
        'alias': 't13',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_PA_DETL_EXTN'
    },
    {
        'model': 'stg_op__bjaz_sh_mem_dtls_extn',
        'alias': 't14',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'company_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'status', 'tgt': 'party_status', 'cast': None}
        ],
        'source_tag': 'BJAZ_SH_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't15',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'insured_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'company_name', 'tgt': 'party_legal_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_starpkg_ff_dtls',
        'alias': 't16',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'age', 'tgt': 'age', 'cast': None},
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'member_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_STARPKG_FF_DTLS'
    },
    {
        'model': 'stg_op__cp_partners',
        'alias': 't17',
        'key_expr': 'part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'date_of_birth', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'date_of_death', 'tgt': 'date_of_death', 'cast': None},
            {'expr': 'first_name', 'tgt': 'first_name', 'cast': None},
            {'expr': 'sex', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'surname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'middle_name', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'after_title', 'tgt': 'name_suffix', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'institution_name', 'tgt': 'party_legal_name', 'cast': None},
            {'expr': 'short_name', 'tgt': 'partyshortname', 'cast': None},
            {'expr': 'partner_type', 'tgt': 'party_type_code', 'cast': None},
            {'expr': 'before_title', 'tgt': 'salutation', 'cast': None}
        ],
        'source_tag': 'CP_PARTNERS'
    },
    {
        'model': 'stg_op__ocp_interested_parties',
        'alias': 't18',
        'key_expr': 'partner_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'customer_name_text', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'OCP_INTERESTED_PARTIES'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_personal_dtls',
        'alias': 't19',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'fname', 'tgt': 'first_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'lname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'mname', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'fullname', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'birth_place', 'tgt': 'placeofbirth', 'cast': None},
            {'expr': 'prefix', 'tgt': 'salutation', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_rel_persion_dtls',
        'alias': 't20',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'fname', 'tgt': 'first_name', 'cast': None},
            {'expr': 'lname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'mname', 'tgt': 'middle_name', 'cast': None},
            {'expr': 'prefix', 'tgt': 'salutation', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_REL_PERSION_DTLS'
    },
    {
        'model': 'stage_kyc__bjaz_t_ckyc_search',
        'alias': 't21',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'full_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_SEARCH'
    },
    {
        'model': 'stage_kyc__bjaz_t_ekyc',
        'alias': 't22',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'full_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_EKYC'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_auth',
        'alias': 't23',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'full_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_AUTH'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_details',
        'alias': 't24',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'request_dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'policy_name', 'tgt': 'party_display_name', 'cast': None},
            {'expr': 'request_full_name', 'tgt': 'party_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_DETAILS'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_incoming',
        'alias': 't25',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'full_name', 'tgt': 'party_full_name', 'cast': None},
            {'expr': 'customer_type', 'tgt': 'party_type_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_INCOMING'
    },
    {
        'model': 'stage_kyc__bjaz_t_kyc_ocr',
        'alias': 't26',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dob', 'tgt': 'date_of_birth', 'cast': None},
            {'expr': 'gender', 'tgt': 'gender_code', 'cast': None},
            {'expr': 'surname', 'tgt': 'last_name', 'cast': None},
            {'expr': 'nationality', 'tgt': 'nationality', 'cast': None},
            {'expr': 'place_of_birth', 'tgt': 'placeofbirth', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_OCR'
    }
] -%}
{%- set output_columns = ['age', 'date_of_birth', 'date_of_death', 'first_name', 'gender_code', 'last_name', 'middle_name', 'name_suffix', 'nationality', 'party_display_name', 'party_full_name', 'party_legal_name', 'partyshortname', 'party_status', 'party_type_code', 'placeofbirth', 'salutation'] -%}
{%- set coalesce_rules = {
    'age': ['t4', 't5', 't6', 't7', 't8', 't9', 't11', 't13', 't14', 't15', 't16'],
    'date_of_birth': ['t3', 't4', 't5', 't6', 't7', 't8', 't9', 't11', 't13', 't14', 't15', 't16', 't17', 't19', 't21', 't22', 't23', 't24', 't25', 't26'],
    'date_of_death': ['t17'],
    'first_name': ['t2', 't17', 't19', 't20'],
    'gender_code': ['t3', 't4', 't5', 't6', 't7', 't8', 't9', 't11', 't14', 't15', 't16', 't17', 't19', 't21', 't22', 't23', 't25', 't26'],
    'last_name': ['t2', 't5', 't17', 't19', 't20', 't26'],
    'middle_name': ['t2', 't5', 't17', 't19', 't20'],
    'name_suffix': ['t17'],
    'nationality': ['t17', 't19', 't26'],
    'party_display_name': ['t10', 't24'],
    'party_full_name': ['t1', 't2', 't3', 't4', 't5', 't6', 't7', 't8', 't9', 't10', 't11', 't12', 't13', 't14', 't15', 't16', 't17', 't18', 't19', 't21', 't22', 't23', 't24', 't25'],
    'party_legal_name': ['t2', 't7', 't14', 't15', 't17'],
    'partyshortname': ['t17'],
    'party_status': ['t0', 't6', 't8', 't14'],
    'party_type_code': ['t17', 't25'],
    'placeofbirth': ['t0', 't19', 't26'],
    'salutation': ['t17', 't19', 't20']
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
