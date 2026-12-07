{{ config(materialized='view') }}
-- MERGED from stg2_aug_product_terms_bjaz_trv_rate_master_cft_yn, stg2_aug_product_terms_bjaz_trv_rate_master_area.

-- TRAVEL MERGED per-table stage() for SAT_PRODUCT_TERMS, table 'BJAZ_TRV_RATE_MASTER'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_rate_master'
hashed_columns:
  PRODUCT_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CFT_ELIGIBLE_INDICATOR'
      - 'PLAN_GEOGRAPHICAL_ZONE'
derived_columns:
  PARENT_BK: 'plan'
  PARENT_NK: "'HUB_PRODUCT|' || (plan)"
  CFT_ELIGIBLE_INDICATOR: 'cft_yn'
  PLAN_GEOGRAPHICAL_ZONE: 'area'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_RATE_MASTER'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
