{{ config(materialized='view') }}
-- stg2 for HUB_PRODUCT: old leg stg2_hub_ba_trv_data_policy_dtls__product_travel_plan_no
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  PRODUCT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "travel_plan_no"
  PARENT_NK: "'HUB_PRODUCT|' || (travel_plan_no)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
