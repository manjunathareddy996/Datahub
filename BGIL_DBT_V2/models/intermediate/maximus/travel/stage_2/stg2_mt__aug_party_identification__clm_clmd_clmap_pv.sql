{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_IDENTIFICATION (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_identification; never coalesced. Multi-active key = IDENTIFICATION_TYPE_CODE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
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
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(unique_customer_id), ''), nullif(trim(customerid), '')) end),''))"
  IDENTIFICATION_TYPE_CODE_CK: "'PAN'"
  EIA_CREDIT_REQUIRED_INDICATOR: "cast(null as varchar)"
  EIA_DETAILS_NARRATIVE: "cast(null as varchar)"
  EIA_HELD_INDICATOR: "cast(null as varchar)"
  EIA_LINKED_DATE: "cast(null as varchar)"
  EIA_REQUIRED_INDICATOR: "cast(null as varchar)"
  IDENTIFICATION_DETAILS_NARRATIVE: "cast(null as varchar)"
  IDENTIFICATION_VERIFICATION_STATUS: "cast(null as varchar)"
  NAME_AS_PER_IDENTIFICATION_DOCUMENT: "name_as_per_pan"
  OVD_CATEGORY_OTHER_DESCRIPTION: "cast(null as varchar)"
  PAN_AADHAAR_LINKED_INDICATOR: "cast(null as varchar)"
  PASSPORT_DETAIL_DESCRIPTION: "cast(null as varchar)"
  PASSPORT_FILE_NUMBER: "cast(null as varchar)"
  PASSPORT_ISSUING_COUNTRY: "cast(null as varchar)"
  PROOF_OF_ADDRESS_OTHER_DESCRIPTION: "cast(null as varchar)"
  STATE_WISE_GSTIN_REGISTRATION_DETAILS: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
