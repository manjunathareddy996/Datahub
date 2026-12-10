{{ config(materialized='view') }}
-- stg2 for AUG_QUOTE_COVERAGE_LINE_MT: hashes QUOTE_HKEY and HASHDIFF on the stitched row (stitch_aug_quote_coverage_line_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_quote_coverage_line_mt'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
