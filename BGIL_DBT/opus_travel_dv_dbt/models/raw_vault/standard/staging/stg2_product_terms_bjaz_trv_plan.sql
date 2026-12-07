{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns PLAN_GEOGRAPHICAL_ZONE (was stg2_aug_product_terms_bjaz_trv_plan_area).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_PRODUCT_TERMS, table 'BJAZ_TRV_PLAN'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_plan'
hashed_columns:
  PRODUCT_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'MAXIMUM_POLICY_TERM'
      - 'PLAN_GEOGRAPHICAL_ZONE'
derived_columns:
  PARENT_BK: 'plan_id'
  PARENT_NK: "'HUB_PRODUCT|' || (plan_id)"
  MAXIMUM_POLICY_TERM: 'max_days'
  PLAN_GEOGRAPHICAL_ZONE: 'area'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_PLAN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
