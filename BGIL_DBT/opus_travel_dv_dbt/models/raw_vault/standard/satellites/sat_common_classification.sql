{{ config(materialized='incremental') }}
-- TRAVEL STANDARD-MODEL sat() for SAT_COMMON_CLASSIFICATION (parent HUB_PARTY) -- stitch-backed, 2 table(s).
-- Source: stg2_common_classification_trv over stitch_common_classification_trv, which stitches
-- BA_TRV_DATA_POLICY_DTLS and BJAZ_TRV_LOADER_DATA (payer anchor) into ONE row per party (replaces the
-- former union of stg2_common_classification_ba_trv_data_policy_dtls_payer / _bjaz_trv_loader_data_payer).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_common_classification_trv'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'CATEGORY_CODE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_common_classification_trv: 'OPUS_TRAVEL'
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
                        'stg2_common_classification_trv': ['CATEGORY_CODE']
                    }) }}
