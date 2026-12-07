{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns MULTI_YEAR_INDICATOR, AGE_ELIGIBILITY_BYPASS_INDICATOR, CFT_ELIGIBLE_INDICATOR (was stg2_aug_product_terms_ba_trv_plan_mst_multi_year_yn, stg2_aug_product_terms_ba_trv_plan_mst_age_bypass_yn, stg2_aug_product_terms_ba_trv_plan_mst_cft_yn).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_PRODUCT_TERMS, table 'BA_TRV_PLAN_MST'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__ba_trv_plan_mst'
hashed_columns:
  PRODUCT_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'GEOGRAPHY_RESTRICTION'
      - 'FAMILY_DEFINITION'
      - 'MAXIMUM_ENTRY_AGE'
      - 'MAXIMUM_POLICY_TERM'
      - 'MINIMUM_ENTRY_AGE'
      - 'MINIMUM_POLICY_TERM'
      - 'MULTI_YEAR_INDICATOR'
      - 'AGE_ELIGIBILITY_BYPASS_INDICATOR'
      - 'CFT_ELIGIBLE_INDICATOR'
derived_columns:
  PARENT_BK: 'plan_no'
  PARENT_NK: "'HUB_PRODUCT|' || (plan_no)"
  GEOGRAPHY_RESTRICTION: 'area_code_nos'
  FAMILY_DEFINITION: 'family_plan_yn'
  MAXIMUM_ENTRY_AGE: 'plan_max_age_to'
  MAXIMUM_POLICY_TERM: 'plan_max_days'
  MINIMUM_ENTRY_AGE: 'plan_min_age_from'
  MINIMUM_POLICY_TERM: 'plan_min_days'
  MULTI_YEAR_INDICATOR: 'multi_year_yn'
  AGE_ELIGIBILITY_BYPASS_INDICATOR: 'age_bypass_yn'
  CFT_ELIGIBLE_INDICATOR: 'cft_yn'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BA_TRV_PLAN_MST'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
