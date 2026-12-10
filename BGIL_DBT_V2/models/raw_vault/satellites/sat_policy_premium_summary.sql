{{ config(materialized='incremental') }}
-- Merged SAT_POLICY_PREMIUM_SUMMARY: one active row per POLICY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_policy_premium_summary, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_policy_premium_summary'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADDITIONAL_PREMIUM_AMOUNT'
  - 'ADMINISTRATION_CHARGES_AMOUNT'
  - 'AUTO_ADJUSTED_PREMIUM_AMOUNT'
  - 'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT'
  - 'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT'
  - 'BANK_CHARGES_AMOUNT'
  - 'BASE_PREMIUM'
  - 'GROSS_PREMIUM'
  - 'LOADING_AMOUNT'
  - 'MANUAL_REFUND_AMOUNT'
  - 'NET_PREMIUM'
  - 'NET_PREMIUM_IN_PREMIUM_CURRENCY'
  - 'POLICY_PREMIUM_IN_BASE_CURRENCY'
  - 'POLICY_PREMIUM_IN_TRANSACTION_CURRENCY'
  - 'POLICY_PREMIUM_VALUE'
  - 'PREMIUM_AFTER_LOADING_AMOUNT'
  - 'PREMIUM_BEFORE_LOADING_AMOUNT'
  - 'PREMIUM_CALCULATOR_URN'
  - 'PREMIUM_CURRENCY_CODE'
  - 'PREMIUM_CURRENCY_EXCHANGE_RATE'
  - 'PREMIUM_FLOAT_ACCOUNT_TYPE'
  - 'PREMIUM_OUTSTANDING'
  - 'PREMIUM_RATE_PERCENTAGE'
  - 'REFUND_AMOUNT'
  - 'SERVICE_CHARGE_AMOUNT'
  - 'TOTAL_FEES_AMOUNT'
  - 'TOTAL_PREMIUM_COLLECTED'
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
