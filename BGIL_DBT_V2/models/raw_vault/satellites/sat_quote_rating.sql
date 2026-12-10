{{ config(materialized='incremental') }}
-- Merged SAT_QUOTE_RATING: one active row per QUOTE_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). QUOTE_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_quote_rating, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_quote_rating'
src_pk: 'QUOTE_SYSTEM_HKEY'
src_extra_columns:
  - 'QUOTE_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADDITIONAL_PREMIUM_AMOUNT'
  - 'ADMINISTRATION_CHARGES_AMOUNT'
  - 'AMOUNT_RECEIVED'
  - 'AUTO_ADJUSTED_PREMIUM_AMOUNT'
  - 'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT'
  - 'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT'
  - 'BANK_CHARGES_AMOUNT'
  - 'BASE_PREMIUM'
  - 'CESS_AMOUNT'
  - 'CGST_AMOUNT'
  - 'COMMISSION_AMOUNT'
  - 'COMMISSION_CHANGE_EFFECTIVE_DATE'
  - 'COVER_LEVEL_SUM_INSURED_TRANSACTION_CURRENCY_CODE'
  - 'DISCOUNT_AMOUNT'
  - 'ELAPSED_PERIOD_PREMIUM_AMOUNT'
  - 'GROSS_PREMIUM'
  - 'GST_BIFURCATION'
  - 'GST_TDS_AMOUNT'
  - 'GST_TYPE'
  - 'IGST_AMOUNT'
  - 'LOADING_AMOUNT'
  - 'MANUAL_REFUND_AMOUNT'
  - 'NET_PREMIUM'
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
  - 'PREMIUM_FREQUENCY'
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
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
