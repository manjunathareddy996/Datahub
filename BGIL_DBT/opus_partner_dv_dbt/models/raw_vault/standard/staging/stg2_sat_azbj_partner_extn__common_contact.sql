{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL per-table stage() for SAT_COMMON_CONTACT, table 'AZBJ_PARTNER_EXTN'.

{%- set yaml_metadata -%}
source_model: 'stg_partner__azbj_partner_extn'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ALTERNATE_EMAIL_ADDRESS'
      - 'ALTERNATE_MOBILE_NUMBER'
      - 'LANDLINE_NUMBER'
      - 'PREFERRED_CONTACT_TIME'
derived_columns:
  PARENT_BK: 'part_id'
  PARENT_NK: "'HUB_PARTY|' || (part_id)"
  ALTERNATE_EMAIL_ADDRESS: "IFF(email_2 IS NULL AND alt_email_id IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('EMAIL_2', email_2, 'ALT_EMAIL_ID', alt_email_id)))"
  ALTERNATE_MOBILE_NUMBER: 'alt_mobile_no'
  LANDLINE_NUMBER: "IFF(telephone3::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('TELEPHONE3', telephone3::varchar)))"
  PREFERRED_CONTACT_TIME: 'preferred_contact_opt'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_AZBJ_PARTNER_EXTN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
