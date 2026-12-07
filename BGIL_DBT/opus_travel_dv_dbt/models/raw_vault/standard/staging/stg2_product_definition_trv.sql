{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL stage() pass for stitch_product_definition_trv -- serves SAT_PRODUCT_DEFINITION.
-- PRODUCT_HKEY hashed once here (namespaced: 'HUB_PRODUCT|' || raw key), same formula as the
-- former per-table stg2s and the HUB_PRODUCT feeds, so keys are unchanged.
{%- set yaml_metadata -%}
source_model: 'stitch_product_definition_trv'
hashed_columns:
  PRODUCT_HKEY: 'PRODUCT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PRODUCT_CATEGORY'
      - 'PRODUCT_CODE'
      - 'PRODUCT_DISPLAY_NAME'
      - 'PRODUCT_NAME'
      - 'PRODUCT_STATUS'
derived_columns:
  PRODUCT_NK: "'HUB_PRODUCT|' || PARENT_BK"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
