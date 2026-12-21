{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_KYC_PARTY_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__aug_kyc_party, the single source_model of sat_aug_kyc_party_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_m_kyc_driving_licence',
        'alias': 't0',
        'key_expr': "nullif('LICENCE:' || upper(trim(coalesce(licence_number,''))), 'LICENCE:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'expiry_date', 'tgt': 'verification_result_valid_until_date', 'cast': None},
            {'expr': 'citizenship', 'tgt': 'verified_citizenship', 'cast': None},
            {'expr': 'dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'father_name', 'tgt': 'verified_father_name', 'cast': None},
            {'expr': 'name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'verified_gender_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_M_KYC_DRIVING_LICENCE'
    },
    {
        'model': 'stg_op__bjaz_m_kyc_gstn',
        'alias': 't1',
        'key_expr': "nullif('GSTIN:' || upper(trim(coalesce(gstin_number,''))), 'GSTIN:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'expiry_date', 'tgt': 'verification_result_valid_until_date', 'cast': None},
            {'expr': 'legal_name', 'tgt': 'verified_legal_name', 'cast': None},
            {'expr': 'trade_name', 'tgt': 'verified_trade_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_M_KYC_GSTN'
    },
    {
        'model': 'stg_op__bjaz_m_kyc_pan',
        'alias': 't2',
        'key_expr': "nullif('PAN:' || upper(trim(coalesce(pan_number,''))), 'PAN:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'expiry_date', 'tgt': 'verification_result_valid_until_date', 'cast': None},
            {'expr': 'name', 'tgt': 'verified_full_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_M_KYC_PAN'
    },
    {
        'model': 'stg_op__bjaz_m_kyc_passport',
        'alias': 't3',
        'key_expr': "nullif('PASSPORT:' || upper(trim(coalesce(passport_number,''))), 'PASSPORT:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'expiry_date', 'tgt': 'verification_result_valid_until_date', 'cast': None},
            {'expr': 'dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'full_name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'name', 'tgt': 'verified_given_name', 'cast': None},
            {'expr': 'surname', 'tgt': 'verified_surname', 'cast': None}
        ],
        'source_tag': 'BJAZ_M_KYC_PASSPORT'
    },
    {
        'model': 'stg_op__bjaz_m_kyc_voter',
        'alias': 't4',
        'key_expr': "nullif('VOTER:' || upper(trim(coalesce(voter_number,''))), 'VOTER:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'expiry_date', 'tgt': 'verification_result_valid_until_date', 'cast': None},
            {'expr': 'age', 'tgt': 'verified_age', 'cast': None},
            {'expr': 'name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'gender', 'tgt': 'verified_gender_code', 'cast': None},
            {'expr': 'relative_name', 'tgt': 'verified_relative_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_M_KYC_VOTER'
    },
    {
        'model': 'stg_op__bjaz_t_ckyc_personal_dtls',
        'alias': 't5',
        'key_expr': "nullif('CKYC:' || upper(trim(coalesce(ckyc_no,''))), 'CKYC:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'num_images', 'tgt': 'document_image_count', 'cast': None},
            {'expr': 'ipv_flag', 'tgt': 'in_person_verification_indicator', 'cast': None},
            {'expr': 'num_localaddress', 'tgt': 'local_address_record_count', 'cast': None},
            {'expr': 'num_related', 'tgt': 'related_person_count', 'cast': None},
            {'expr': 'father_prefix', 'tgt': 'father_name_salutation', 'cast': None},
            {'expr': 'father_fname', 'tgt': 'father_first_name', 'cast': None},
            {'expr': 'father_mname', 'tgt': 'father_middle_name', 'cast': None},
            {'expr': 'father_lname', 'tgt': 'father_last_name', 'cast': None},
            {'expr': 'fatherspouse_flag', 'tgt': 'father_or_spouse_name_type_indicator', 'cast': None},
            {'expr': 'mother_prefix', 'tgt': 'mother_name_salutation', 'cast': None},
            {'expr': 'mother_fname', 'tgt': 'mother_first_name', 'cast': None},
            {'expr': 'mother_mname', 'tgt': 'mother_middle_name', 'cast': None},
            {'expr': 'mother_lname', 'tgt': 'mother_last_name', 'cast': None},
            {'expr': 'maiden_prefix', 'tgt': 'maiden_name_salutation', 'cast': None},
            {'expr': 'maiden_fname', 'tgt': 'maiden_first_name', 'cast': None},
            {'expr': 'maiden_mname', 'tgt': 'maiden_middle_name', 'cast': None},
            {'expr': 'maiden_lname', 'tgt': 'maiden_last_name', 'cast': None},
            {'expr': 'dec_place', 'tgt': 'kyc_declaration_place', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_PERSONAL_DTLS'
    },
    {
        'model': 'stg_op__bjaz_t_ckyc_rel_persion_dtls',
        'alias': 't6',
        'key_expr': "nullif('CKYC:' || upper(trim(coalesce(ckyc_no,''))), 'CKYC:')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'dec_place', 'tgt': 'kyc_declaration_place', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_REL_PERSION_DTLS'
    },
    {
        'model': 'stg_op__bjaz_t_ckyc_search',
        'alias': 't7',
        'key_expr': "nullif(upper(trim(coalesce(category,''))) || ':' || upper(trim(coalesce(input,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'ckyc_response_code', 'tgt': 'verification_response_code', 'cast': None},
            {'expr': 'ckyc_response_message', 'tgt': 'verification_response_message', 'cast': None},
            {'expr': 'ckyc_age', 'tgt': 'verified_age', 'cast': None},
            {'expr': 'ckyc_dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'ckyc_father_name', 'tgt': 'verified_father_name', 'cast': None},
            {'expr': 'ckyc_full_name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'ckyc_gender', 'tgt': 'verified_gender_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_CKYC_SEARCH'
    },
    {
        'model': 'stg_op__bjaz_t_ekyc',
        'alias': 't8',
        'key_expr': "nullif(upper(trim(coalesce(category,''))) || ':' || upper(trim(coalesce(input,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'response_code', 'tgt': 'verification_response_code', 'cast': None},
            {'expr': 'response_message', 'tgt': 'verification_response_message', 'cast': None},
            {'expr': 'ekyc_dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'ekyc_name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'ekyc_gender', 'tgt': 'verified_gender_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_EKYC'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_auth',
        'alias': 't9',
        'key_expr': "nullif(upper(trim(coalesce(category,''))) || ':' || upper(trim(coalesce(input,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'auth_response_code', 'tgt': 'verification_response_code', 'cast': None},
            {'expr': 'auth_response_message', 'tgt': 'verification_response_message', 'cast': None},
            {'expr': 'auth_dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'auth_father_name', 'tgt': 'verified_father_name', 'cast': None},
            {'expr': 'auth_full_name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'auth_gender', 'tgt': 'verified_gender_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_AUTH'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_details',
        'alias': 't10',
        'key_expr': "nullif(upper(trim(coalesce(category,''))) || ':' || upper(trim(coalesce(input,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'response_dob', 'tgt': 'verified_date_of_birth', 'cast': None},
            {'expr': 'poi_response_full_name', 'tgt': 'verified_full_name', 'cast': None},
            {'expr': 'kyc_deactivate_date', 'tgt': 'kyc_deactivation_date', 'cast': None},
            {'expr': 'kyc_deactivate_reason', 'tgt': 'kyc_deactivation_reason', 'cast': None},
            {'expr': 'kyc_version', 'tgt': 'kyc_version', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_DETAILS'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_name_match',
        'alias': 't11',
        'key_expr': "nullif(upper(trim(coalesce(category,''))) || ':' || upper(trim(coalesce(input,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'score', 'tgt': 'verification_match_score', 'cast': None},
            {'expr': 'request_name', 'tgt': 'verification_requested_name', 'cast': None},
            {'expr': 'response_date', 'tgt': 'verification_response_date', 'cast': None},
            {'expr': 'response_name', 'tgt': 'verification_returned_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_NAME_MATCH'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_ocr',
        'alias': 't12',
        'key_expr': "nullif(upper(trim(coalesce(field_type,''))) || ':' || upper(trim(coalesce(field_value,''))), ':')",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'customer_kyc_consent', 'tgt': 'perform_kyc_verification_consent_indicator', 'cast': None},
            {'expr': 'poa_policy_name_consent', 'tgt': 'use_poa_name_as_policy_name_consent_indicator', 'cast': None},
            {'expr': 'poi_policy_name_consent', 'tgt': 'use_poi_name_as_policy_name_consent_indicator', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_OCR'
    }
] -%}
{%- set output_columns = ['document_image_count', 'father_first_name', 'father_last_name', 'father_middle_name', 'father_name_salutation', 'father_or_spouse_name_type_indicator', 'in_person_verification_indicator', 'kyc_deactivation_date', 'kyc_deactivation_reason', 'kyc_declaration_place', 'kyc_version', 'local_address_record_count', 'maiden_first_name', 'maiden_last_name', 'maiden_middle_name', 'maiden_name_salutation', 'mother_first_name', 'mother_last_name', 'mother_middle_name', 'mother_name_salutation', 'perform_kyc_verification_consent_indicator', 'related_person_count', 'use_poa_name_as_policy_name_consent_indicator', 'use_poi_name_as_policy_name_consent_indicator', 'verification_match_score', 'verification_requested_name', 'verification_response_code', 'verification_response_date', 'verification_response_message', 'verification_result_valid_until_date', 'verification_returned_name', 'verified_age', 'verified_citizenship', 'verified_date_of_birth', 'verified_father_name', 'verified_full_name', 'verified_gender_code', 'verified_given_name', 'verified_legal_name', 'verified_relative_name', 'verified_surname', 'verified_trade_name'] -%}
{%- set coalesce_rules = {
    'document_image_count': ['t5'],
    'father_first_name': ['t5'],
    'father_last_name': ['t5'],
    'father_middle_name': ['t5'],
    'father_name_salutation': ['t5'],
    'father_or_spouse_name_type_indicator': ['t5'],
    'in_person_verification_indicator': ['t5'],
    'kyc_deactivation_date': ['t10'],
    'kyc_deactivation_reason': ['t10'],
    'kyc_declaration_place': ['t6', 't5'],
    'kyc_version': ['t10'],
    'local_address_record_count': ['t5'],
    'maiden_first_name': ['t5'],
    'maiden_last_name': ['t5'],
    'maiden_middle_name': ['t5'],
    'maiden_name_salutation': ['t5'],
    'mother_first_name': ['t5'],
    'mother_last_name': ['t5'],
    'mother_middle_name': ['t5'],
    'mother_name_salutation': ['t5'],
    'perform_kyc_verification_consent_indicator': ['t12'],
    'related_person_count': ['t5'],
    'use_poa_name_as_policy_name_consent_indicator': ['t12'],
    'use_poi_name_as_policy_name_consent_indicator': ['t12'],
    'verification_match_score': ['t11'],
    'verification_requested_name': ['t11'],
    'verification_response_code': ['t7', 't8', 't9'],
    'verification_response_date': ['t11'],
    'verification_response_message': ['t7', 't8', 't9'],
    'verification_result_valid_until_date': ['t0', 't1', 't2', 't3', 't4'],
    'verification_returned_name': ['t11'],
    'verified_age': ['t4', 't7'],
    'verified_citizenship': ['t0'],
    'verified_date_of_birth': ['t0', 't3', 't7', 't8', 't9', 't10'],
    'verified_father_name': ['t0', 't7', 't9'],
    'verified_full_name': ['t0', 't2', 't3', 't4', 't7', 't8', 't9', 't10'],
    'verified_gender_code': ['t0', 't4', 't7', 't8', 't9'],
    'verified_given_name': ['t3'],
    'verified_legal_name': ['t1'],
    'verified_relative_name': ['t4'],
    'verified_surname': ['t3'],
    'verified_trade_name': ['t1']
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
    cast(null as varchar) as consent_place,
    cast(null as varchar) as entity_legal_form_other_description,
    cast(null as varchar) as identification_application_received_date,
    cast(null as varchar) as identification_application_type,
    cast(null as varchar) as identification_issuing_country,
    cast(null as varchar) as identification_registry_last_updated_date,
    cast(null as varchar) as isd_country_code,
    cast(null as varchar) as pan_holder_category,
    cast(null as varchar) as relative_or_guardian_name,
    cast(null as varchar) as role_description_others,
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
