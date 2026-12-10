{{ config(materialized='incremental') }}
-- Merged SAT_AUG_QUOTE_COVERAGE_LINE: one active row per QUOTE_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). QUOTE_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_quote_coverage_line, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_quote_coverage_line'
src_pk: 'QUOTE_SYSTEM_HKEY'
src_extra_columns:
  - 'QUOTE_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ACE_VARIANT_DEDUCTIBLE_AMOUNT'
  - 'AMBULANCE_SUB_COVER_VALUE'
  - 'COMMON_CARRIER_TYPE'
  - 'COVERAGE_BASE_CURRENCY_CODE'
  - 'COVERAGE_END_DATE'
  - 'COVERAGE_LEVEL_EXCHANGE_RATE'
  - 'COVERAGE_LIMIT_AMOUNT'
  - 'COVERAGE_MANUAL_DESCRIPTION'
  - 'COVERAGE_PREMIUM_IN_BASE_CURRENCY'
  - 'COVERAGE_PREMIUM_IN_TRANSACTION_CURRENCY'
  - 'COVERAGE_START_DATE'
  - 'COVERAGE_SUM_INSURED_CURRENCY_CODE'
  - 'COVERAGE_SUM_INSURED_IN_BASE_CURRENCY'
  - 'COVERAGE_SUM_INSURED_IN_TRANSACTION_CURRENCY'
  - 'COVERAGE_TRANSACTION_CURRENCY_CODE'
  - 'CO_PAYMENT_PERCENTAGE'
  - 'DEDUCTIBLE_AMOUNT'
  - 'DEDUCTIBLE_AMOUNT_FOR_INDIA_LOSSES'
  - 'DEDUCTIBLE_AMOUNT_FOR_OVERSEAS_LOSSES'
  - 'DEDUCTIBLE_APPLICATION_BASIS'
  - 'DEDUCTIBLE_COMPUTATION_BASIS'
  - 'DEDUCTIBLE_DESCRIPTOR'
  - 'ENDORSEMENT_PREMIUM'
  - 'FACULTATIVE_REINSURANCE_INDICATOR'
  - 'FACULTATIVE_REINSURANCE_PERCENTAGE'
  - 'GROSS_PREMIUM'
  - 'MAXIMUM_COVER_PERIOD_DAYS'
  - 'MAXIMUM_SUM_INSURED'
  - 'NET_PREMIUM_IN_PREMIUM_CURRENCY'
  - 'NUMBER_OF_DAYS_COVERED'
  - 'NUMBER_OF_WEEKS_COVERED'
  - 'TRAVEL_INCONVENIENCE_SUB_COVER_VALUE'
  - 'TRIP_CANCELLATION_SUB_COVER_VALUE'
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
