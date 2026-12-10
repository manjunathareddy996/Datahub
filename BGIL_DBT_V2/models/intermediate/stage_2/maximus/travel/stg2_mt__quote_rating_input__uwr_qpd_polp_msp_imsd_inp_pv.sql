{{ config(materialized='view') }}
-- stg2 for SAT_QUOTE_RATING_INPUT (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_quote_rating_input; never coalesced. Multi-active key = FACTOR_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_qpd_polp_msp_imsd_inp_pv__sat_quote_rating_input'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'FACTOR_CODE'
      - 'FACTOR_VALUE'
      - 'PREMIUM_IMPACT'
      - 'RELATIVITY_APPLIED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || (QUOTE_BK)"
  FACTOR_CODE: "FACTOR_CODE"
  FACTOR_VALUE: "FACTOR_VALUE"
  PREMIUM_IMPACT: "PREMIUM_IMPACT"
  RELATIVITY_APPLIED: "RELATIVITY_APPLIED"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
