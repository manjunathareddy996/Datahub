{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_IDENTIFICATION (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_identification; never coalesced. Multi-active key = IDENTIFICATION_TYPE_CODE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_ins_mbr_pp_sp_pv__aug_sat_aug_party_identification'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'IDENTIFICATION_TYPE_CODE_CK'
      - 'EIA_CREDIT_REQUIRED_INDICATOR'
      - 'EIA_DETAILS_NARRATIVE'
      - 'EIA_HELD_INDICATOR'
      - 'EIA_LINKED_DATE'
      - 'EIA_REQUIRED_INDICATOR'
      - 'IDENTIFICATION_DETAILS_NARRATIVE'
      - 'IDENTIFICATION_VERIFICATION_STATUS'
      - 'NAME_AS_PER_IDENTIFICATION_DOCUMENT'
      - 'OVD_CATEGORY_OTHER_DESCRIPTION'
      - 'PAN_AADHAAR_LINKED_INDICATOR'
      - 'PASSPORT_DETAIL_DESCRIPTION'
      - 'PASSPORT_FILE_NUMBER'
      - 'PASSPORT_ISSUING_COUNTRY'
      - 'PROOF_OF_ADDRESS_OTHER_DESCRIPTION'
      - 'STATE_WISE_GSTIN_REGISTRATION_DETAILS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (PARTY_BK__INSURED_MEMBER)"
  IDENTIFICATION_TYPE_CODE_CK: "IDENTIFICATION_TYPE_CODE"
  EIA_CREDIT_REQUIRED_INDICATOR: "EIA_CREDIT_REQUIRED_INDICATOR"
  EIA_DETAILS_NARRATIVE: "EIA_DETAILS_NARRATIVE"
  EIA_HELD_INDICATOR: "EIA_HELD_INDICATOR"
  EIA_LINKED_DATE: "EIA_LINKED_DATE::timestamp_ntz"
  EIA_REQUIRED_INDICATOR: "EIA_REQUIRED_INDICATOR"
  IDENTIFICATION_DETAILS_NARRATIVE: "IDENTIFICATION_DETAILS_NARRATIVE"
  IDENTIFICATION_VERIFICATION_STATUS: "IDENTIFICATION_VERIFICATION_STATUS"
  NAME_AS_PER_IDENTIFICATION_DOCUMENT: "NAME_AS_PER_IDENTIFICATION_DOCUMENT"
  OVD_CATEGORY_OTHER_DESCRIPTION: "OVD_CATEGORY_OTHER_DESCRIPTION"
  PAN_AADHAAR_LINKED_INDICATOR: "PAN_AADHAAR_LINKED_INDICATOR"
  PASSPORT_DETAIL_DESCRIPTION: "PASSPORT_DETAIL_DESCRIPTION"
  PASSPORT_FILE_NUMBER: "PASSPORT_FILE_NUMBER"
  PASSPORT_ISSUING_COUNTRY: "PASSPORT_ISSUING_COUNTRY"
  PROOF_OF_ADDRESS_OTHER_DESCRIPTION: "PROOF_OF_ADDRESS_OTHER_DESCRIPTION"
  STATE_WISE_GSTIN_REGISTRATION_DETAILS: "STATE_WISE_GSTIN_REGISTRATION_DETAILS"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
