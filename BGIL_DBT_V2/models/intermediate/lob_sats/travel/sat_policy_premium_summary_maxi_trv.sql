{{ config(materialized='incremental') }}
-- AutomateDV sat for POLICY_PREMIUM_SUMMARY_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__policy_premium_summary'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BASE_PREMIUM'
  - 'GROSS_PREMIUM'
  - 'LOADING_AMOUNT'
  - 'NET_PREMIUM'
  - 'PREMIUM_OUTSTANDING'
  - 'REFUND_AMOUNT'
  - 'TOTAL_PREMIUM_COLLECTED'
  - 'ADDITIONAL_PREMIUM_AMOUNT'
  - 'ADMINISTRATION_CHARGES_AMOUNT'
  - 'AUTO_ADJUSTED_PREMIUM_AMOUNT'
  - 'AUTO_ADJUSTMENT_DISCOUNT_LIMIT_AMOUNT'
  - 'AUTO_ADJUSTMENT_LOADING_LIMIT_AMOUNT'
  - 'BANK_CHARGES_AMOUNT'
  - 'MANUAL_REFUND_AMOUNT'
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
  - 'PREMIUM_RATE_PERCENTAGE'
  - 'SERVICE_CHARGE_AMOUNT'
  - 'TOTAL_FEES_AMOUNT'
  - 'WRITE_OFF_WAIVER_INDICATOR'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
