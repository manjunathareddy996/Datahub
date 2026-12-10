{{ config(materialized='view') }}
-- stg2 for CLAIM_FRAUD_MT: hashes CLAIM_HKEY and HASHDIFF on the stitched row (stitch_claim_fraud_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_fraud_mt'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'INVESTIGATION_REFERENCE'
      - 'INVESTIGATION_STATUS'
      - 'FRAUD_SEVERITY_GRADE'
      - 'MATERIAL_NON_DISCLOSURE_INDICATOR'
      - 'NON_DISCLOSURE_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
