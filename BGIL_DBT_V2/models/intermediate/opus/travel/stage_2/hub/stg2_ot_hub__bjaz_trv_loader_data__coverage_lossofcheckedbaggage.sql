{{ config(materialized='view') }}
-- stg2 for HUB_COVERAGE: old leg stg2_hub_bjaz_trv_loader_data__coverage_lossofcheckedbaggage
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_data'
hashed_columns:
  COVERAGE_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "policy_ref || '|' || 'TRV_CHECKED_BAGGAGE_LOSS'"
  PARENT_NK: "'HUB_COVERAGE|' || (policy_ref || '|' || 'TRV_CHECKED_BAGGAGE_LOSS')"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
