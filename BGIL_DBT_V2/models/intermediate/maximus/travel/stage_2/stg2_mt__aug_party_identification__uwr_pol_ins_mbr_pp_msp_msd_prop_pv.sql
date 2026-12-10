{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_IDENTIFICATION (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_identification; never coalesced. Multi-active key = IDENTIFICATION_TYPE_CODE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_mbr_pp_msp_msd_prop_pv'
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
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  IDENTIFICATION_TYPE_CODE_CK: "'PASSPORT'"
  EIA_CREDIT_REQUIRED_INDICATOR: "cast(null as varchar)"
  EIA_DETAILS_NARRATIVE: "cast(null as varchar)"
  EIA_HELD_INDICATOR: "cast(null as varchar)"
  EIA_LINKED_DATE: "cast(null as varchar)"
  EIA_REQUIRED_INDICATOR: "cast(null as varchar)"
  IDENTIFICATION_DETAILS_NARRATIVE: "cast(null as varchar)"
  IDENTIFICATION_VERIFICATION_STATUS: "cast(null as varchar)"
  NAME_AS_PER_IDENTIFICATION_DOCUMENT: "cast(null as varchar)"
  OVD_CATEGORY_OTHER_DESCRIPTION: "cast(null as varchar)"
  PAN_AADHAAR_LINKED_INDICATOR: "cast(null as varchar)"
  PASSPORT_DETAIL_DESCRIPTION: "cast(null as varchar)"
  PASSPORT_FILE_NUMBER: "passport_file_no"
  PASSPORT_ISSUING_COUNTRY: "passport_issue_country"
  PROOF_OF_ADDRESS_OTHER_DESCRIPTION: "cast(null as varchar)"
  STATE_WISE_GSTIN_REGISTRATION_DETAILS: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
