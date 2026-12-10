{{ config(materialized='view') }}
-- stg2 for SAT_AUG_QUOTE_COVERAGE_SCHEDULE (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_quote_coverage_schedule; never coalesced. Multi-active key = COVERAGE_REFERENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_qpd_polp_msp_imsd_inp_pv__aug_sat_aug_quote_coverage_schedule'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COVERAGE_REFERENCE'
      - 'COVERAGE_DURATION'
      - 'DEDUCTIBLE_AMOUNT'
      - 'DELAY_TRIGGER_THRESHOLD'
      - 'EXCLUDED_COUNTRIES'
      - 'EXCLUDED_EVENTS'
      - 'ITEMS_COVERED'
      - 'PREMIUM_BASIS'
      - 'SUB_COVER_SELECTION'
      - 'SUM_INSURED_AMOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || (QUOTE_BK)"
  COVERAGE_REFERENCE: "COVERAGE_REFERENCE"
  COVERAGE_DURATION: "COVERAGE_DURATION"
  DEDUCTIBLE_AMOUNT: "DEDUCTIBLE_AMOUNT"
  DELAY_TRIGGER_THRESHOLD: "DELAY_TRIGGER_THRESHOLD"
  EXCLUDED_COUNTRIES: "EXCLUDED_COUNTRIES"
  EXCLUDED_EVENTS: "EXCLUDED_EVENTS"
  ITEMS_COVERED: "ITEMS_COVERED"
  PREMIUM_BASIS: "PREMIUM_BASIS"
  SUB_COVER_SELECTION: "SUB_COVER_SELECTION"
  SUM_INSURED_AMOUNT: "SUM_INSURED_AMOUNT"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
