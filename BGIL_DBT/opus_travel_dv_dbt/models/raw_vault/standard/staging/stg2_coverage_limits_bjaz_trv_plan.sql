{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns CURRENCY_CODE, DEDUCTIBLE_DESCRIPTION, LIMIT_DESCRIPTION (was stg2_aug_coverage_limits_bjaz_trv_plan_currency, stg2_aug_coverage_limits_bjaz_trv_plan_deductible_desc, stg2_aug_coverage_limits_bjaz_trv_plan_limit_desc).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_COVERAGE_LIMITS, table 'BJAZ_TRV_PLAN'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_plan'
hashed_columns:
  COVERAGE_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DEDUCTIBLE_AMOUNT'
      - 'LIMIT_AMOUNT'
      - 'CURRENCY_CODE'
      - 'DEDUCTIBLE_DESCRIPTION'
      - 'LIMIT_DESCRIPTION'
derived_columns:
  PARENT_BK: 'cover_code'
  PARENT_NK: "'HUB_COVERAGE|' || (cover_code)"
  DEDUCTIBLE_AMOUNT: 'deductable_amt'
  LIMIT_AMOUNT: 'limit'
  CURRENCY_CODE: 'currency'
  DEDUCTIBLE_DESCRIPTION: 'deductible_desc'
  LIMIT_DESCRIPTION: 'limit_desc'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_PLAN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
