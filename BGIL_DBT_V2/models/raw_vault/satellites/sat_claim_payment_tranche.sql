{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_PAYMENT_TRANCHE: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = TRANCHE_NUMBER.
-- Keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra column for joins to the parent.
-- Loads union_claim_payment_tranche: a stitch per payment (claim payment + its property pivot + its claim-risk billing row),
-- one row per TRANCHE_NUMBER (TransactionId, else bill number, else the payment row hash), so the multi-active rows are kept.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_claim_payment_tranche);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_claim_payment_tranche'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'TRANCHE_NUMBER'
src_payload:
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
