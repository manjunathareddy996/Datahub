{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_BENEFIT_HEAD: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = BENEFIT_HEAD_CODE.
-- Keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra column for joins to the parent.
-- Loads union_claim_benefit_head (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_claim_benefit_head);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_claim_benefit_head'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'BENEFIT_HEAD_CODE'
src_payload:
  - 'APPROVED_AMOUNT'
  - 'CLAIMED_AMOUNT'
  - 'DEDUCTION_AMOUNT'
  - 'DEDUCTION_REASON'
  - 'HEAD_DESCRIPTION'
  - 'SUB_LIMIT_APPLIED'
  - 'AMOUNT_IN_EXCESS_OF_SUM_INSURED'
  - 'BENEFIT_LIMIT_AMOUNT_USD'
  - 'CLAIMED_AMOUNT_BREAKUP'
  - 'COVER_SUM_INSURED_AMOUNT'
  - 'COVER_SUM_INSURED_CURRENCY'
  - 'DEDUCTIBLE_AMOUNT'
  - 'DEDUCTIBLE_COMMENT'
  - 'DEDUCTIBLE_WAIVED_INDICATOR'
  - 'DEDUCTION_AMOUNT_BREAKUP'
  - 'EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR'
  - 'HEAD_LINE_PARTICULARS'
  - 'HEAD_SUM_INSURED_AMOUNT'
  - 'PANDEMIC_COVER_APPLICABLE_INDICATOR'
  - 'SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR'
  - 'SUM_INSURED_VALIDATION_OVERRIDE_REMARKS'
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
