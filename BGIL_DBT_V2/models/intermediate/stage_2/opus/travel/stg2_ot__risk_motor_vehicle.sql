{{ config(materialized='view') }}
-- stg2 for RISK_MOTOR_VEHICLE_OT: single source (BJAZ_TRV_LOADER_LOG_TABLE), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes RISK_OBJECT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_log_table'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CHASSIS_NUMBER'
      - 'CUBIC_CAPACITY'
      - 'ENGINE_NUMBER'
      - 'MAKE'
      - 'MANUFACTURING_YEAR'
      - 'MODEL'
      - 'REGISTRATION_NUMBER'
      - 'SEATING_CAPACITY'
      - 'VEHICLE_SUB_CLASS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "policynumber"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (policynumber)"
  CHASSIS_NUMBER: "chassisno"
  CUBIC_CAPACITY: "cc"
  ENGINE_NUMBER: "engineno"
  MAKE: "make"
  MANUFACTURING_YEAR: "yearofmfg"
  MODEL: "model"
  REGISTRATION_NUMBER: "registrationno"
  SEATING_CAPACITY: "seatingcapacity"
  VEHICLE_SUB_CLASS: "subtype"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_TRV_LOADER_LOG_TABLE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
