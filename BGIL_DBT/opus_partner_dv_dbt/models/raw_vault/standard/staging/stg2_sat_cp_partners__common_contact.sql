{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL per-table stage() for SAT_COMMON_CONTACT, table 'CP_PARTNERS'.

{%- set yaml_metadata -%}
source_model: 'stg_partner__cp_partners'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMAIL_ADDRESS'
      - 'FAX_NUMBER'
      - 'LANDLINE_NUMBER'
derived_columns:
  PARENT_BK: 'part_id'
  PARENT_NK: "'HUB_PARTY|' || (part_id)"
  EMAIL_ADDRESS: "IFF(email::varchar IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('EMAIL', email::varchar)))"
  FAX_NUMBER: 'fax'
  LANDLINE_NUMBER: "IFF(telephone IS NULL AND telephone2 IS NULL AND contact1 IS NULL AND contact2 IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT_KEEP_NULL('TELEPHONE', telephone, 'TELEPHONE2', telephone2, 'CONTACT1', contact1, 'CONTACT2', contact2)))"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_CP_PARTNERS'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
