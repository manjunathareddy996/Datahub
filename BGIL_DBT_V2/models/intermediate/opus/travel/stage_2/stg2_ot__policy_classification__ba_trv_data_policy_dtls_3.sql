{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_CLASSIFICATION (Opus Travel), source BA_TRV_DATA_POLICY_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_classification; never coalesced. Multi-active key = CLASSIFICATION_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CLASSIFICATION_TYPE'
      - 'CLASSIFICATION_VALUE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (trv_data_no)"
  CLASSIFICATION_TYPE: "'business_type'"
  CLASSIFICATION_VALUE: "type_of_business"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BA_TRV_DATA_POLICY_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
