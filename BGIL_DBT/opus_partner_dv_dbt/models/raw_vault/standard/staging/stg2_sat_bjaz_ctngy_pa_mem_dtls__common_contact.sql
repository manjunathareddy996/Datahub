{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL per-table stage() for SAT_COMMON_CONTACT, table 'BJAZ_CTNGY_PA_MEM_DTLS'.

{%- set yaml_metadata -%}
source_model: 'stg_partner__bjaz_ctngy_pa_mem_dtls'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMAIL_ADDRESS'
      - 'FAX_NUMBER'
      - 'LANDLINE_NUMBER'
      - 'MOBILE_NUMBER'
derived_columns:
  PARENT_BK: 'partner_id'
  PARENT_NK: "'HUB_PARTY|' || (partner_id)"
  EMAIL_ADDRESS: "IFF(email_id::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('EMAIL_ID', email_id::varchar)))"
  FAX_NUMBER: 'fax'
  LANDLINE_NUMBER: "IFF(telephone_no::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('TELEPHONE_NO', telephone_no::varchar)))"
  MOBILE_NUMBER: "IFF(mobile_no::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('MOBILE_NO', mobile_no::varchar)))"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_BJAZ_CTNGY_PA_MEM_DTLS'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
