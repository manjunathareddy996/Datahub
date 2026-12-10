{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_PREMIUM_HEAD (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_premium_head; never coalesced. Multi-active key = ADJUSTED_INDICATOR, COVERAGE_REFERENCE, PREMIUM_HEAD_CODE, SECTION.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_polp_msp_msd_prop_pv__sat_policy_premium_head'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADJUSTED_INDICATOR'
      - 'COVERAGE_REFERENCE'
      - 'PREMIUM_HEAD_CODE'
      - 'SECTION'
      - 'BASE_AMOUNT'
      - 'LOADING_AMOUNT'
      - 'NET_HEAD_PREMIUM'
      - 'PREMIUM_BASIS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (POLICY_BK)"
  ADJUSTED_INDICATOR: "ADJUSTED_INDICATOR"
  COVERAGE_REFERENCE: "COVERAGE_REFERENCE"
  PREMIUM_HEAD_CODE: "PREMIUM_HEAD_CODE"
  SECTION: "SECTION"
  BASE_AMOUNT: "BASE_AMOUNT"
  LOADING_AMOUNT: "LOADING_AMOUNT"
  NET_HEAD_PREMIUM: "NET_HEAD_PREMIUM"
  PREMIUM_BASIS: "PREMIUM_BASIS"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
