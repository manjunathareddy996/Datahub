{{ config(materialized='incremental') }}
-- Merged SAT_AUG_QUOTE_COVER_DETAIL: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = COVERAGE_REFERENCE, COVERAGE_SEQUENCE.
-- Keyed on QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). QUOTE_HKEY is kept as an extra column for joins to the parent.
-- Loads union_aug_quote_cover_detail (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_aug_quote_cover_detail);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_aug_quote_cover_detail'
src_pk: 'QUOTE_SYSTEM_HKEY'
src_extra_columns:
  - 'QUOTE_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'COVERAGE_REFERENCE'
  - 'COVERAGE_SEQUENCE'
src_payload:
  - 'BENEFIT_UNIT_IN_HOURS'
  - 'COVER_PERIOD'
  - 'COVER_PREMIUM_AMOUNT'
  - 'COVER_PREMIUM_AMOUNT_IN_BASE_CURRENCY'
  - 'COVER_SUM_INSURED'
  - 'COVER_SUM_INSURED_ACE_VARIANT'
  - 'COVER_SUM_INSURED_FOR_ABROAD_IN_USD'
  - 'COVER_SUM_INSURED_FOR_INDIA_IN_INR'
  - 'PAYOUT_OPTION'
  - 'PRIOR_COVER_PREMIUM_AMOUNT'
  - 'SUB_LIMIT_DETAIL'
  - 'SUM_INSURED_BREAK_UP_DETAIL'
  - 'SUM_INSURED_PER_UNIT'
  - 'TOTAL_COVER_SUM_INSURED'
  - 'TRIP_DELAY_OPTION'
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
