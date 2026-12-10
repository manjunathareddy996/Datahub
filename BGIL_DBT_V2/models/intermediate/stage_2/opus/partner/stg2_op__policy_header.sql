{{ config(materialized='view') }}
-- stg2 for POLICY_HEADER_OP: hashes POLICY_HKEY and HASHDIFF on the stitched row (stitch_policy_header_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_policy_header_op'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'MASTER_POLICY_REFERENCE'
      - 'POLICY_REFERENCE_NUMBER'
      - 'POLICY_TERM'
      - 'RISK_EXPIRY_DATE'
      - 'RISK_INCEPTION_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
