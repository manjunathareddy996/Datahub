{{ config(materialized='view') }}
-- stg2 for PRODUCT_TERMS_OT: hashes PRODUCT_HKEY and HASHDIFF on the stitched row (stitch_product_terms_ot).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_product_terms_ot'
hashed_columns:
  PRODUCT_HKEY: 'PRODUCT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PRODUCT_NK: "'HUB_PRODUCT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
