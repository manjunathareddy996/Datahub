{{ config(materialized='view') }}
-- stg2 for PARTY_KYC_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_kyc_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_kyc_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CKYC_DETAILS_NARRATIVE'
      - 'CKYC_NUMBER_HELD_DECLARED_INDICATOR'
      - 'CKYC_REGISTRATION_STATUS'
      - 'KYC_COMPLETION_DATE'
      - 'KYC_DETAILS_DESCRIPTION'
      - 'KYC_DETAIL_DESCRIPTION'
      - 'KYC_RELATED_DETAILS_DESCRIPTION'
      - 'KYC_STATUS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
