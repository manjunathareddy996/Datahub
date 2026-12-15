{{ config(materialized='incremental') }}
-- Merged SAT_COVERAGE_SUBLIMIT_SCHEDULE: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = ACTIVE_SEQUENCE_NUMBER.
-- Keyed on COVERAGE_SYSTEM_HKEY = hash(COVERAGE_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). COVERAGE_HKEY is kept as an extra column for joins to the parent.
-- Loads union_coverage_sublimit_schedule (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_coverage_sublimit_schedule);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_coverage_sublimit_schedule'
src_pk: 'COVERAGE_SYSTEM_HKEY'
src_extra_columns:
  - 'COVERAGE_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'ACTIVE_SEQUENCE_NUMBER'
src_payload:
  - 'ITEM_DESCRIPTION'
  - 'SUB_LIMIT_AMOUNT'
  - 'SUB_LIMIT_ITEM'
  - 'BENEFIT_AMOUNT'
  - 'DELAY_THRESHOLD_EXCEEDED'
  - 'DELAY_THRESHOLD_EXCEEDED_ACE_VARIANT'
  - 'LIMIT_SUM_INSURED_AMOUNT'
  - 'LOADING_ACE_VARIANT'
  - 'MAIN_SUB_COVER_LOADING_ACE_VARIANT'
  - 'MAIN_SUB_COVER_RATE_PER_TRIP_PER_MILLE'
  - 'MAIN_SUB_COVER_SUM_INSURED_ACE_VARIANT'
  - 'OFFICE_PREMIUM_RATE_PER_MILLE_PER_ANNUM'
  - 'OFFICE_PREMIUM_RATE_PER_MILLE_PER_TRIP'
  - 'RATE_PER_TRIP_PER_MILLE'
  - 'RATING_SLAB_BAND'
  - 'SUB_LIMIT_DEDUCTIBLE_AMOUNT'
  - 'SUB_LIMIT_PERIOD'
  - 'SUM_INSURED_ACE_VARIANT'
  - 'TRIP_TYPE_FOR_INCONVENIENCE_COVER'
  - 'TRIP_TYPE_FOR_TRIP_CALCULATION'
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
