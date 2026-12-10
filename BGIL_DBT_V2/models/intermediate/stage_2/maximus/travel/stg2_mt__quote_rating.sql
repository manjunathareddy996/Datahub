{{ config(materialized='view') }}
-- stg2 for QUOTE_RATING_MT: hashes QUOTE_HKEY and HASHDIFF on the stitched row (stitch_quote_rating_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_quote_rating_mt'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BASE_PREMIUM'
      - 'DISCOUNT_AMOUNT'
      - 'GROSS_PREMIUM'
      - 'LOADING_AMOUNT'
      - 'NET_PREMIUM'
      - 'PREMIUM_FREQUENCY'
      - 'ADDITIONAL_PREMIUM_AMOUNT'
      - 'ADMINISTRATION_CHARGES_AMOUNT'
      - 'AMOUNT_RECEIVED'
      - 'AUTO_ADJUSTED_PREMIUM_AMOUNT'
      - 'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT'
      - 'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT'
      - 'BANK_CHARGES_AMOUNT'
      - 'CESS_AMOUNT'
      - 'CGST_AMOUNT'
      - 'COMMISSION_AMOUNT'
      - 'COMMISSION_CHANGE_EFFECTIVE_DATE'
      - 'COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE'
      - 'ELAPSED_PERIOD_PREMIUM_AMOUNT'
      - 'GST_BIFURCATION'
      - 'GST_TDS_AMOUNT'
      - 'GST_TYPE'
      - 'IGST_AMOUNT'
      - 'MANUAL_REFUND_AMOUNT'
      - 'NET_PREMIUM_IN_PREMIUM_CURRENCY'
      - 'NEW_PREMIUM_INDICATOR'
      - 'POLICY_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE'
      - 'POLICY_PREMIUM_IN_BASE_CURRENCY'
      - 'POLICY_PREMIUM_IN_TRANSACTION_CURRENCY'
      - 'POLICY_PREMIUM_VALUE'
      - 'PREMIUM_ADJUSTMENT_AMOUNT'
      - 'PREMIUM_ADJUSTMENT_TYPE'
      - 'PREMIUM_AFTER_LOADING_AMOUNT'
      - 'PREMIUM_AMOUNT_IN_BHD'
      - 'PREMIUM_BEFORE_LOADING_AMOUNT'
      - 'PREMIUM_CALCULATOR_URN'
      - 'PREMIUM_COLLECTED_AMOUNT'
      - 'PREMIUM_CURRENCY_CODE'
      - 'PREMIUM_CURRENCY_EXCHANGE_RATE'
      - 'PREMIUM_FLOAT_ACCOUNT_TYPE'
      - 'PRIVILEGE_SCHEME_CODE'
      - 'REFUND_AMOUNT'
      - 'RETAINED_ADMIN_CHARGES_AMOUNT'
      - 'RISK_LOADING_TYPE'
      - 'RISK_PREMIUM_IN_BASE_CURRENCY'
      - 'RISK_PREMIUM_IN_TRANSACTION_CURRENCY'
      - 'SERVICE_CHARGE_AMOUNT'
      - 'SGST_AMOUNT'
      - 'STAMP_DUTY_RECEIPT_NUMBER'
      - 'TOTAL_FEES_AMOUNT'
      - 'TOTAL_PREMIUM_COLLECTED'
      - 'TOTAL_PREMIUM_DUE'
      - 'TOTAL_TAX_AMOUNT'
      - 'TRAVELLING_COMPANION_DISCOUNT_AMOUNT'
      - 'UNEXPIRED_PERIOD_PREMIUM_AMOUNT'
      - 'UTGST_AMOUNT'
      - 'WRITE_OFF_WAIVER_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
