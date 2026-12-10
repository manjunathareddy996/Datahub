{{ config(materialized='view') }}
-- stg2 for COVERAGE_CONDITIONS_OT: single source (BJAZ_TRV_PLAN), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes COVERAGE_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_plan'
hashed_columns:
  COVERAGE_HKEY: 'COVERAGE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CONDITION_DESCRIPTION'
      - 'WAITING_PERIOD_CONDITION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "cover_code"
  COVERAGE_NK: "'HUB_COVERAGE|' || (cover_code)"
  CONDITION_DESCRIPTION: "claim_cover_desc"
  WAITING_PERIOD_CONDITION: "deductable_time"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_TRV_PLAN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
