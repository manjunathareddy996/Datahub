{{ config(materialized='view') }}
-- stg2 for PRODUCT_DEFINITION_OT: hashes PRODUCT_HKEY and HASHDIFF on the stitched row (stitch_product_definition_ot).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_product_definition_ot'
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
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PRODUCT_NK: "'HUB_PRODUCT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
