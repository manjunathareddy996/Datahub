{{ config(materialized='incremental') }}
-- Merged SAT_AUG_POLICY_COVERAGE_SCHEDULE: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK.
-- Keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra column for joins to the parent.
-- Loads union_aug_policy_coverage_schedule (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_aug_policy_coverage_schedule);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_aug_policy_coverage_schedule'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'COVERAGE_REFERENCE_CK'
  - 'COVERAGE_SEQUENCE_CK'
src_payload:
  - 'ACE_VARIANT_DEDUCTIBLE_AMOUNT'
  - 'AMBULANCE_SUB_COVER_VALUE'
  - 'BENEFIT_UNIT_IN_HOURS'
  - 'BUSINESS_EVENT_CODE'
  - 'COMMON_CARRIER_TYPE'
  - 'COVERAGE_BASE_CURRENCY_CODE'
  - 'COVERAGE_LEVEL_EXCHANGE_RATE'
  - 'COVERAGE_MANUAL_DESCRIPTION'
  - 'COVERAGE_SUM_INSURED_CURRENCY_CODE'
  - 'COVERAGE_TERM'
  - 'COVERAGE_TRANSACTION_CURRENCY_CODE'
  - 'DEDUCTIBLE_AMOUNT_FOR_INDIA_LOSSES'
  - 'DEDUCTIBLE_AMOUNT_FOR_OVERSEAS_LOSSES'
  - 'DEDUCTIBLE_APPLICATION_BASIS'
  - 'DEDUCTIBLE_COMPUTATION_BASIS'
  - 'DEDUCTIBLE_DESCRIPTOR'
  - 'FACULTATIVE_REINSURANCE_INDICATOR'
  - 'FACULTATIVE_REINSURANCE_PERCENTAGE'
  - 'MAXIMUM_COVER_PERIOD_DAYS'
  - 'MAXIMUM_SUM_INSURED'
  - 'NUMBER_OF_DAYS_COVERED'
  - 'NUMBER_OF_WEEKS_COVERED'
  - 'PAYOUT_OPTION'
  - 'PREMIUM_FOR_COVERAGE_IN_BASE_CURRENCY'
  - 'SUB_LIMIT_DETAIL'
  - 'SUM_INSURED_IN_BASE_CURRENCY'
  - 'TRAVEL_INCONVENIENCE_SUB_COVER_VALUE'
  - 'TRIP_CANCELLATION_SUB_COVER_VALUE'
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
