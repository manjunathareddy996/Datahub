{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_QUOTE_COVERAGE_LINE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_quote_coverage_line'
src_pk: 'QUOTE_HKEY'
src_extra_columns:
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
