{{ config(materialized='incremental') }}
-- Merged SAT_AUG_QUOTE_COVERAGE_SCHEDULE: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = COVERAGE_REFERENCE.
-- Keyed on QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). QUOTE_HKEY is kept as an extra column for joins to the parent.
-- Loads union_aug_quote_coverage_schedule (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_aug_quote_coverage_schedule);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_aug_quote_coverage_schedule'
src_pk: 'QUOTE_SYSTEM_HKEY'
src_extra_columns:
  - 'QUOTE_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'COVERAGE_REFERENCE'
src_payload:
  - 'COVERAGE_DURATION'
  - 'DEDUCTIBLE_AMOUNT'
  - 'DELAY_TRIGGER_THRESHOLD'
  - 'EXCLUDED_COUNTRIES'
  - 'EXCLUDED_EVENTS'
  - 'ITEMS_COVERED'
  - 'PREMIUM_BASIS'
  - 'SUB_COVER_SELECTION'
  - 'SUM_INSURED_AMOUNT'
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
