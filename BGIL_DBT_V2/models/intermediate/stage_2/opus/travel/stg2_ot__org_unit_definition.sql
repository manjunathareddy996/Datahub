{{ config(materialized='view') }}
-- stg2 for ORG_UNIT_DEFINITION_OT: single source (BA_TRV_DATA_POLICY_DTLS), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes ORG_UNIT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COST_CENTRE_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "location_code"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (location_code)"
  COST_CENTRE_CODE: "cost_center"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BA_TRV_DATA_POLICY_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
