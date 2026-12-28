{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_PAYMENT_TRANCHE (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_payment_tranche; never coalesced. Multi-active key = TRANCHE_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
-- Join helpers for union_claim_payment_tranche (not in the HASHDIFF): PAYMENT_RECORD_HASH ties a CLAIM_PAYMENT row
-- to its PAYMENTPROPERTY pivot row, BILL_NO ties a payment to its risk-attribute billing row, TRANSACTION_ID is the tranche key.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'TRANCHE_NUMBER'
      - 'APPROVAL_REFERENCE'
      - 'FINAL_INDICATOR'
      - 'GROSS_AMOUNT'
      - 'HOLD_INDICATOR'
      - 'HOLD_REASON'
      - 'NET_AMOUNT'
      - 'PAYMENT_DATE'
      - 'PAYMENT_MODE'
      - 'PAYMENT_TYPE'
      - 'STATUS'
      - 'AOL_MODE_CODE'
      - 'CASHLESS_CLAIM_TYPE'
      - 'DAMAGE_TYPE_CODE'
      - 'FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME'
      - 'FIXED_DEPOSIT_RECEIPT_TENURE'
      - 'INTEREST_AMOUNT'
      - 'PAYABLE_INDICATOR'
      - 'PAYMENT_AUTHORISATION_DATE'
      - 'PAYMENT_DUE_DATE'
      - 'PAYMENT_NARRATION'
      - 'PAYMENT_REFERENCE_NUMBER'
      - 'PAYMENT_RELEASE_CONFIRMED_INDICATOR'
      - 'PAYMENT_REMARKS'
      - 'POLICY_SECTION_CODE'
      - 'PORTAL_PAYMENT_REFERENCE_NUMBER'
      - 'RESERVE_HEAD_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),''))"
  TRANCHE_NUMBER: "coalesce(nullif(trim(w1_claimpaymentid), ''),'')"
  APPROVAL_REFERENCE: "cast(null as varchar)"
  FINAL_INDICATOR: "cast(null as varchar)"
  GROSS_AMOUNT: "total_amount_including_taxtransaction_currency"
  HOLD_INDICATOR: "cast(null as varchar)"
  HOLD_REASON: "cast(null as varchar)"
  NET_AMOUNT: "cast(null as varchar)"
  PAYMENT_DATE: "cast(null as varchar)"
  PAYMENT_MODE: "cast(null as varchar)"
  PAYMENT_TYPE: "payment_type"
  STATUS: "claim_payment_status"
  AOL_MODE_CODE: "aol_mode"
  CASHLESS_CLAIM_TYPE: "cashless_claim_type"
  DAMAGE_TYPE_CODE: "type_of_damage"
  FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME: "cast(null as varchar)"
  FIXED_DEPOSIT_RECEIPT_TENURE: "cast(null as varchar)"
  INTEREST_AMOUNT: "interest_amount"
  PAYABLE_INDICATOR: "cast(null as varchar)"
  PAYMENT_AUTHORISATION_DATE: "payment_authorization_date::timestamp_ntz"
  PAYMENT_DUE_DATE: "cast(null as varchar)"
  PAYMENT_NARRATION: "cast(null as varchar)"
  PAYMENT_REFERENCE_NUMBER: "cast(null as varchar)"
  PAYMENT_RELEASE_CONFIRMED_INDICATOR: "cast(null as varchar)"
  PAYMENT_REMARKS: "cast(null as varchar)"
  POLICY_SECTION_CODE: "section"
  PORTAL_PAYMENT_REFERENCE_NUMBER: "cast(null as varchar)"
  RESERVE_HEAD_CODE: "cast(null as varchar)"
  PAYMENT_RECORD_HASH: "parent_record_hash"
  BILL_NO: "reference_bill_no"
  TRANSACTION_ID: "transactionid"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
