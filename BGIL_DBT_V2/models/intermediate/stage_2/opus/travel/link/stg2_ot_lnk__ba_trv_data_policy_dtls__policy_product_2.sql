{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_PRODUCT: old stg2_lnk_policy_product (opus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  PRODUCT_HKEY: 'PRODUCT_NK'
  POLICY_PRODUCT_HKEY: 'POLICY_PRODUCT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || ((trv_data_no))"
  PRODUCT_NK: "'HUB_PRODUCT|' || ((travel_plan_no))"
  POLICY_PRODUCT_NK: "'LNK_POLICY_PRODUCT|' || ((trv_data_no)) || '|' || ((travel_plan_no))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
