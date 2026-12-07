{{ config(materialized='incremental') }}
-- TRAVEL STANDARD-MODEL sat() for SAT_PRODUCT_DEFINITION (parent HUB_PRODUCT) -- stitch-backed, 3 table(s).
-- Source: stg2_product_definition_trv over stitch_product_definition_trv, which stitches BA_TRV_DATA_POLICY_DTLS,
-- BA_TRV_PLAN_MST and BJAZ_TRV_LOADER_DATA into ONE row per product key (replaces the former union of
-- stg2_product_definition_ba_trv_data_policy_dtls / _ba_trv_plan_mst / _bjaz_trv_loader_data).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_product_definition_trv'
src_pk: 'PRODUCT_HKEY'
src_payload:
  - 'PRODUCT_CATEGORY'
  - 'PRODUCT_CODE'
  - 'PRODUCT_DISPLAY_NAME'
  - 'PRODUCT_NAME'
  - 'PRODUCT_STATUS'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_product_definition_trv: 'OPUS_TRAVEL'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_product_definition_trv': ['PRODUCT_CATEGORY', 'PRODUCT_CODE', 'PRODUCT_DISPLAY_NAME', 'PRODUCT_NAME', 'PRODUCT_STATUS']
                    }) }}
