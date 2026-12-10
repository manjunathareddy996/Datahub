{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_PROVIDER_BILLING (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_provider_billing; never coalesced. Multi-active key = BILL_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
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
  BILL_NUMBER: "coalesce(nullif(trim(reference_bill_no), ''),'')"
  APPROVED_AMOUNT: "cast(null as varchar)"
  BILLED_AMOUNT: "cast(null as varchar)"
  BILL_STATUS_TYPE: "cast(null as varchar)"
  DISALLOWANCE_REASON: "cast(null as varchar)"
  DISALLOWED_AMOUNT: "cast(null as varchar)"
  ADMISSIBLE_AMOUNT_IN_INR: "cast(null as varchar)"
  APPLICABLE_TERM_END_DATE: "cast(null as varchar)"
  APPLICABLE_TERM_START_DATE: "cast(null as varchar)"
  ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT: "cast(null as varchar)"
  BALANCE_SUM_INSURED_AMOUNT: "cast(null as varchar)"
  BILLED_AMOUNT_IN_BILL_CURRENCY: "cast(null as varchar)"
  BILL_AMOUNT_BREAKUP: "cast(null as varchar)"
  BILL_CURRENCY_CODE: "cast(null as varchar)"
  BILL_DISCOUNT_AMOUNT: "cast(null as varchar)"
  BILL_LINE_PARTICULARS: "cast(null as varchar)"
  BILL_PAYABLE_REASON: "cast(null as varchar)"
  DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY: "cast(null as varchar)"
  DISALLOWANCE_BREAKUP: "cast(null as varchar)"
  EXCHANGE_RATE_APPLICABLE_DATE: "cast(null as varchar)"
  EXCHANGE_RATE_TO_INR: "cast(null as varchar)"
  EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY: "cast(null as varchar)"
  FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY: "cast(null as varchar)"
  FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY: "cast(null as varchar)"
  NON_ADMISSIBLE_AMOUNT: "cast(null as varchar)"
  NON_ADMISSIBLE_REMARKS: "cast(null as varchar)"
  PROVIDER_FACILITY_NAME: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
