{{ config(materialized='view') }}
-- stg2 for PARTY_IDENTIFICATION_OP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_identification_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_identification_op'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AADHAAR_NUMBER'
      - 'AGE_PROOF_TYPE'
      - 'EIA_NUMBER'
      - 'GSTIN'
      - 'GST_REGISTRATION_STATUS'
      - 'GST_TAXPAYER_TYPE'
      - 'IDENTIFICATION_NUMBER'
      - 'PAN_NUMBER'
      - 'PASSPORT_NUMBER'
      - 'TAN_NUMBER'
      - 'VATREGISTRATIONNUMBER'
      - 'VOTER_ID_NUMBER'
      - 'CKYCNUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
