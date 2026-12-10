{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_COVERAGE_SCHEDULE (Opus Partner), source BA_HCP_DT_MEM: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_coverage_schedule; never coalesced. Multi-active key = COVERAGE_REFERENCE, COVERAGE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__ba_hcp_dt_mem'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COVERAGE_REFERENCE'
      - 'COVERAGE_SEQUENCE'
      - 'COVERAGE_END_DATE'
      - 'COVERAGE_OPTED_INDICATOR'
      - 'COVERAGE_START_DATE'
      - 'CO_PAYMENT_PERCENTAGE'
      - 'DEDUCTIBLE_AMOUNT'
      - 'LIMIT_AMOUNT'
      - 'PREMIUM_FOR_COVERAGE'
      - 'SUM_INSURED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (contract_id)"
  COVERAGE_REFERENCE: "cast(null as varchar)"
  COVERAGE_SEQUENCE: "mem_seqno"
  COVERAGE_END_DATE: "cast(null as varchar)"
  COVERAGE_OPTED_INDICATOR: "cast(null as varchar)"
  COVERAGE_START_DATE: "cast(null as varchar)"
  CO_PAYMENT_PERCENTAGE: "cast(null as varchar)"
  DEDUCTIBLE_AMOUNT: "cast(null as varchar)"
  LIMIT_AMOUNT: "cast(null as varchar)"
  PREMIUM_FOR_COVERAGE: "cast(null as varchar)"
  SUM_INSURED: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BA_HCP_DT_MEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
