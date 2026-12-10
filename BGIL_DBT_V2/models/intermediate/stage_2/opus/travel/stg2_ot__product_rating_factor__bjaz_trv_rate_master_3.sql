{{ config(materialized='view') }}
-- stg2 for SAT_PRODUCT_RATING_FACTOR (Opus Travel), source BJAZ_TRV_RATE_MASTER: multi-active, so no stitch.
-- Unioned with the other sources in union_product_rating_factor; never coalesced. Multi-active key = ACTIVE_SEQUENCE_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_rate_master'
hashed_columns:
  PRODUCT_HKEY: 'PRODUCT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACTIVE_SEQUENCE_NUMBER'
      - 'VALUE_RANGE_FROM'
      - 'VALUE_RANGE_TO'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PRODUCT_NK: "'HUB_PRODUCT|' || (plan)"
  ACTIVE_SEQUENCE_NUMBER: "'days_band'"
  VALUE_RANGE_FROM: "days_from"
  VALUE_RANGE_TO: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_TRV_RATE_MASTER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
