{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns EFFECTIVE_DATE, COVERAGE_SEQUENCE (was stg2_aug_coverage_definition_bjaz_trv_plan_eff_date, stg2_aug_coverage_definition_bjaz_trv_plan_sequence_covers).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_COVERAGE_DEFINITION, table 'BJAZ_TRV_PLAN'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_plan'
hashed_columns:
  COVERAGE_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COVERAGE_DESCRIPTION'
      - 'PERIL_COVERED'
      - 'EFFECTIVE_DATE'
      - 'COVERAGE_SEQUENCE'
derived_columns:
  PARENT_BK: 'cover_code'
  PARENT_NK: "'HUB_COVERAGE|' || (cover_code)"
  COVERAGE_DESCRIPTION: 'cover_desc'
  PERIL_COVERED: 'type_of_claim'
  EFFECTIVE_DATE: 'eff_date'
  COVERAGE_SEQUENCE: 'sequence_covers'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_PLAN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
