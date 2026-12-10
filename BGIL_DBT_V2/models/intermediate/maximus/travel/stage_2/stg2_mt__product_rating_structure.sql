{{ config(materialized='view') }}
-- stg2 for PRODUCT_RATING_STRUCTURE_MT: hashes PRODUCT_HKEY and HASHDIFF on the stitched row (stitch_product_rating_structure_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_product_rating_structure_mt'
hashed_columns:
  PRODUCT_HKEY: 'PRODUCT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DEPOSIT_PREMIUM_INDICATOR'
      - 'RATE_BASIS'
      - 'DEPOSIT_PREMIUM_BASIS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PRODUCT_NK: "'HUB_PRODUCT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
