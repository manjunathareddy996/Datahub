{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_COVERAGE_SCHEDULE (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_coverage_schedule; never coalesced. Multi-active key = COVERAGE_REFERENCE, COVERAGE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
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
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when nullif(trim(w1_policyno),'') is not null then nullif(trim(w1_policyno), '') end),''))"
  COVERAGE_REFERENCE: "'PA'"
  COVERAGE_SEQUENCE: "1::number"
  COVERAGE_END_DATE: "pa_cover_expiry_date::timestamp_ntz"
  COVERAGE_OPTED_INDICATOR: "cast(null as varchar)"
  COVERAGE_START_DATE: "pa_cover_inception_date::timestamp_ntz"
  CO_PAYMENT_PERCENTAGE: "cast(null as varchar)"
  DEDUCTIBLE_AMOUNT: "cast(null as varchar)"
  LIMIT_AMOUNT: "cast(null as varchar)"
  PREMIUM_FOR_COVERAGE: "cast(null as varchar)"
  SUM_INSURED: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
