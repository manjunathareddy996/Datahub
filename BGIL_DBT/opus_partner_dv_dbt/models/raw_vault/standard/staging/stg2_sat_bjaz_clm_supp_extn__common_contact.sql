{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL per-table stage() for SAT_COMMON_CONTACT, table 'BJAZ_CLM_SUPP_EXTN'.

{%- set yaml_metadata -%}
source_model: 'stg_partner__bjaz_clm_supp_extn'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMAIL_ADDRESS'
      - 'LANDLINE_NUMBER'
      - 'MOBILE_NUMBER'
      - 'STD_CODE'
derived_columns:
  PARENT_BK: 'partner_id'
  PARENT_NK: "'HUB_PARTY|' || (partner_id)"
  EMAIL_ADDRESS: "IFF(email_id IS NULL AND supp_email IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('EMAIL_ID', email_id, 'SUPP_EMAIL', supp_email)))"
  LANDLINE_NUMBER: "IFF(phone_details::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('PHONE_DETAILS', phone_details::varchar)))"
  MOBILE_NUMBER: "IFF(mobile_no::varchar IS NULL AND supp_mobile::varchar IS NULL AND contact_person_mob1::varchar IS NULL AND contact_person_mob2::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('MOBILE_NO', mobile_no::varchar, 'SUPP_MOBILE', supp_mobile::varchar, 'CONTACT_PERSON_MOB1', contact_person_mob1::varchar, 'CONTACT_PERSON_MOB2', contact_person_mob2::varchar)))"
  STD_CODE: 'std_code'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_BJAZ_CLM_SUPP_EXTN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
