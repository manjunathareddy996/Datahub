{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_PROVIDER_BILLING (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_provider_billing; never coalesced. Multi-active key = BILL_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BILL_NUMBER'
      - 'APPROVED_AMOUNT'
      - 'BILLED_AMOUNT'
      - 'BILL_STATUS_TYPE'
      - 'DISALLOWANCE_REASON'
      - 'DISALLOWED_AMOUNT'
      - 'ADMISSIBLE_AMOUNT_IN_INR'
      - 'APPLICABLE_TERM_END_DATE'
      - 'APPLICABLE_TERM_START_DATE'
      - 'ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT'
      - 'BALANCE_SUM_INSURED_AMOUNT'
      - 'BILLED_AMOUNT_IN_BILL_CURRENCY'
      - 'BILL_AMOUNT_BREAKUP'
      - 'BILL_CURRENCY_CODE'
      - 'BILL_DISCOUNT_AMOUNT'
      - 'BILL_LINE_PARTICULARS'
      - 'BILL_PAYABLE_REASON'
      - 'DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY'
      - 'DISALLOWANCE_BREAKUP'
      - 'EXCHANGE_RATE_APPLICABLE_DATE'
      - 'EXCHANGE_RATE_TO_INR'
      - 'EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY'
      - 'FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY'
      - 'FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY'
      - 'NON_ADMISSIBLE_AMOUNT'
      - 'NON_ADMISSIBLE_REMARKS'
      - 'PROVIDER_FACILITY_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  BILL_NUMBER: "coalesce(nullif(trim(bill_no), ''),'')"
  APPROVED_AMOUNT: "approved_amount"
  BILLED_AMOUNT: "bill_amount"
  BILL_STATUS_TYPE: "bill_status"
  DISALLOWANCE_REASON: "disallowance_reason"
  DISALLOWED_AMOUNT: "disallowed_amount"
  ADMISSIBLE_AMOUNT_IN_INR: "actual_admissible_amount_in_inr"
  APPLICABLE_TERM_END_DATE: "term_end_date::timestamp_ntz"
  APPLICABLE_TERM_START_DATE: "term_start_date::timestamp_ntz"
  ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT: "aga_discount_repricing"
  BALANCE_SUM_INSURED_AMOUNT: "bsi"
  BILLED_AMOUNT_IN_BILL_CURRENCY: "actual_bill_amount"
  BILL_AMOUNT_BREAKUP: "bill_breakup"
  BILL_CURRENCY_CODE: "actual_bill_currency"
  BILL_DISCOUNT_AMOUNT: "discount"
  BILL_LINE_PARTICULARS: "particular"
  BILL_PAYABLE_REASON: "bill_payable_reason"
  DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY: "deduction_in_si_currency"
  DISALLOWANCE_BREAKUP: "disallowed_breakup"
  EXCHANGE_RATE_APPLICABLE_DATE: "applicable_date_of_conversion::timestamp_ntz"
  EXCHANGE_RATE_TO_INR: "conversion_rate_in_inr"
  EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY: "conversion_rate_to_policy_si_currency"
  FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY: "final_admissible_amount_in_bill_currency"
  FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY: "final_admissible_amount_in_policy_si_currency"
  NON_ADMISSIBLE_AMOUNT: "non_admissible_amount"
  NON_ADMISSIBLE_REMARKS: "non_admissible_remarks"
  PROVIDER_FACILITY_NAME: "facility_name"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
