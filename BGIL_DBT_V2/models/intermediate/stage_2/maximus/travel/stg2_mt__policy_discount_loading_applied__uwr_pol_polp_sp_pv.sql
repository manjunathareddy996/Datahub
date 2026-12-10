{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_DISCOUNT_LOADING_APPLIED (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_discount_loading_applied; never coalesced. Multi-active key = ITEM_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_polp_sp_pv__sat_policy_discount_loading_applied'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ITEM_CODE'
      - 'AMOUNT_APPLIED'
      - 'APPLICABILITY_INDICATOR'
      - 'ITEM_TYPE'
      - 'PERCENTAGE_APPLIED'
      - 'RELATIVITY_APPLIED'
      - 'RISK_LOADING_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (POLICY_BK)"
  ITEM_CODE: "ITEM_CODE"
  AMOUNT_APPLIED: "AMOUNT_APPLIED"
  APPLICABILITY_INDICATOR: "cast(null as varchar)"
  ITEM_TYPE: "ITEM_TYPE"
  PERCENTAGE_APPLIED: "PERCENTAGE_APPLIED"
  RELATIVITY_APPLIED: "cast(null as varchar)"
  RISK_LOADING_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
