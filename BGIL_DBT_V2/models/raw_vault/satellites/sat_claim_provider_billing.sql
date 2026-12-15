{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_PROVIDER_BILLING: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = BILL_NUMBER.
-- Keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra column for joins to the parent.
-- Loads union_claim_provider_billing (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_claim_provider_billing);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_claim_provider_billing'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'BILL_NUMBER'
src_payload:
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
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_extra_columns=metadata_dict['src_extra_columns'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}
