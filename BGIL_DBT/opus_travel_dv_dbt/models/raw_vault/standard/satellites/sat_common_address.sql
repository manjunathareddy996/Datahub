{{ config(materialized='incremental') }}
-- TRAVEL STANDARD-MODEL sat() for SAT_COMMON_ADDRESS (parent HUB_LOCATION) -- stitch-backed, 2 table(s).
-- Source: stg2_trv_common_address over stitch_trv_common_address, which stitches BJAZ_TRV_LOADER_DATA
-- (proposer) and BJAZ_TRV_LOADER_LOG_TABLE (insured) into ONE row per location key (replaces
-- the former union of stg2_common_address_bjaz_trv_loader_data / _log_table). Both use the
-- address-point content-hash key. COUNTRY_NAME only comes from the log table.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_trv_common_address'
src_pk: 'LOCATION_HKEY'
src_payload:
  - 'BUILDING_NAME'
  - 'CITY'
  - 'COUNTRY_NAME'
  - 'POSTAL_CODE'
  - 'STATE_NAME'
  - 'STREET_NAME'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_trv_common_address: 'OPUS_TRAVEL'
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
                        'stg2_trv_common_address': ['BUILDING_NAME', 'CITY', 'COUNTRY_NAME', 'POSTAL_CODE', 'STATE_NAME', 'STREET_NAME']
                    }) }}
