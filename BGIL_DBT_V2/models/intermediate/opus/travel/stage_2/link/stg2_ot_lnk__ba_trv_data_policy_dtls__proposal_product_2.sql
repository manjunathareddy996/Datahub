{{ config(materialized='view') }}
-- stg2 for LNK_PROPOSAL_PRODUCT: old stg2_lnk_proposal_product (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  PROPOSAL_HKEY: 'PROPOSAL_NK'
  PRODUCT_HKEY: 'PRODUCT_NK'
  PROPOSAL_PRODUCT_HKEY: 'PROPOSAL_PRODUCT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PROPOSAL_NK: "'HUB_PROPOSAL|' || ((travel_req_no))"
  PRODUCT_NK: "'HUB_PRODUCT|' || ((travel_plan_no))"
  PROPOSAL_PRODUCT_NK: "'LNK_PROPOSAL_PRODUCT|' || ((travel_req_no)) || '|' || ((travel_plan_no))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
