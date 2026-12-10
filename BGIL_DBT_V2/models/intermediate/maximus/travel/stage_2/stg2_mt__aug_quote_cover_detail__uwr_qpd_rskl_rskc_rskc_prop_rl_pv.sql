{{ config(materialized='view') }}
-- stg2 for SAT_AUG_QUOTE_COVER_DETAIL (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_quote_cover_detail; never coalesced. Multi-active key = COVERAGE_REFERENCE, COVERAGE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COVERAGE_REFERENCE'
      - 'COVERAGE_SEQUENCE'
      - 'BENEFIT_UNIT_IN_HOURS'
      - 'COVER_PERIOD'
      - 'COVER_PREMIUM_AMOUNT'
      - 'COVER_PREMIUM_AMOUNT_IN_BASE_CURRENCY'
      - 'COVER_SUM_INSURED'
      - 'COVER_SUM_INSURED_ACE_VARIANT'
      - 'COVER_SUM_INSURED_FOR_ABROAD_IN_USD'
      - 'COVER_SUM_INSURED_FOR_INDIA_IN_INR'
      - 'PAYOUT_OPTION'
      - 'PRIOR_COVER_PREMIUM_AMOUNT'
      - 'SUB_LIMIT_DETAIL'
      - 'SUM_INSURED_BREAK_UP_DETAIL'
      - 'SUM_INSURED_PER_UNIT'
      - 'TOTAL_COVER_SUM_INSURED'
      - 'TRIP_DELAY_OPTION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  COVERAGE_REFERENCE: "'RISK:' || nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(w2_cover_code), '')"
  COVERAGE_SEQUENCE: "'1'"
  BENEFIT_UNIT_IN_HOURS: "unit_in_hours"
  COVER_PERIOD: "period"
  COVER_PREMIUM_AMOUNT: "premium"
  COVER_PREMIUM_AMOUNT_IN_BASE_CURRENCY: "update_cover_premium_in_base_currency"
  COVER_SUM_INSURED: "sum_insured"
  COVER_SUM_INSURED_ACE_VARIANT: "sum_insuredace"
  COVER_SUM_INSURED_FOR_ABROAD_IN_USD: "si_for_abroad_in_usd"
  COVER_SUM_INSURED_FOR_INDIA_IN_INR: "si_for_india_in_inr"
  PAYOUT_OPTION: "payout_optionace"
  PRIOR_COVER_PREMIUM_AMOUNT: "old_premium"
  SUB_LIMIT_DETAIL: "sublimit_details"
  SUM_INSURED_BREAK_UP_DETAIL: "sum_insured_break_up"
  SUM_INSURED_PER_UNIT: "si_per_unit"
  TOTAL_COVER_SUM_INSURED: "total_sum_insured"
  TRIP_DELAY_OPTION: "trip_delay_option"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
