{{ config(materialized='incremental') }}

-- TRAVEL STANDARD-MODEL sat() for SAT_PRODUCT_TERMS (parent HUB_PRODUCT).

-- MERGED: includes the former SAT_AUG_PRODUCT_TERMS columns (AGE_ELIGIBILITY_BYPASS_INDICATOR, CFT_ELIGIBLE_INDICATOR, MULTI_YEAR_INDICATOR, PLAN_GEOGRAPHICAL_ZONE).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_product_terms_ba_trv_plan_mst'
  - 'stg2_product_terms_bjaz_trv_plan'
  - 'stg2_product_terms_bjaz_trv_rate_master'
src_pk: 'PRODUCT_HKEY'
src_payload:
  - 'FAMILY_DEFINITION'
  - 'GEOGRAPHY_RESTRICTION'
  - 'MAXIMUM_ENTRY_AGE'
  - 'MAXIMUM_POLICY_TERM'
  - 'MINIMUM_ENTRY_AGE'
  - 'MINIMUM_POLICY_TERM'
  - 'AGE_ELIGIBILITY_BYPASS_INDICATOR'
  - 'CFT_ELIGIBLE_INDICATOR'
  - 'MULTI_YEAR_INDICATOR'
  - 'PLAN_GEOGRAPHICAL_ZONE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_product_terms_ba_trv_plan_mst: 'OPUS_TRAVEL'
  stg2_product_terms_bjaz_trv_plan: 'OPUS_TRAVEL'
  stg2_product_terms_bjaz_trv_rate_master: 'OPUS_TRAVEL'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map']) }}
