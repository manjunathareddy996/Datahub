{{ config(materialized='view') }}
-- stg2 for AUG_QUOTE_TERMS_MT: hashes QUOTE_HKEY and HASHDIFF on the stitched row (stitch_aug_quote_terms_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_quote_terms_mt'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CANCELLATION_PREMIUM_BASIS'
      - 'CHILD_POLICY_PLAN_CODE'
      - 'CO_INSURANCE_INDICATOR'
      - 'CUSTOMISED_PRODUCT_INDICATOR'
      - 'EXCLUDED_COUNTRIES_DESCRIPTION'
      - 'EXCLUDED_COUNTRIES_REMARKS'
      - 'EXCLUDED_EVENTS_DESCRIPTION'
      - 'EXCLUDED_EVENTS_REMARKS'
      - 'JURISDICTION_COUNTRY_CODE'
      - 'MANDATORY_QUESTIONNAIRE_INDICATOR'
      - 'UNDERWRITING_RULES_BYPASSED_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
