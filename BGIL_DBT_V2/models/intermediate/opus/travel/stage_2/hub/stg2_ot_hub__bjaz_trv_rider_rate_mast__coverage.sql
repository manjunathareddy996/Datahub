{{ config(materialized='view') }}
-- stg2 for HUB_COVERAGE: old leg stg2_hub_bjaz_trv_rider_rate_mast__coverage
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_rider_rate_mast'
hashed_columns:
  COVERAGE_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "rider_seq_no"
  PARENT_NK: "'HUB_COVERAGE|' || (rider_seq_no)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
