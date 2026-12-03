{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER STANDARD-MODEL sat() for SAT_COMMON_ADDRESS (HUB_LOCATION grain) -- stitch-backed, 11 table(s).
-- Source: stg2_common_address (ONE stg2 over stitch_common_address, which now also carries the
-- 8 KYC branches formerly in stitch_kyc_common_address / stg2_kyc_common_address).
-- ADDRESS_VARIANT is an OBJECT column ({SOURCE_TABLE: concatenated address}) via src_object_columns,
-- built in stg2_common_address. ADDRESS_LINE_1/2/3 are kept for now (testing).

{%- set yaml_metadata -%}
source_model:
  - 'stg2_common_address'
src_pk: 'LOCATION_HKEY'
src_payload:
  - 'ADDRESS_LINE_1'
  - 'ADDRESS_LINE_2'
  - 'ADDRESS_LINE_3'
  - 'BUILDING_NAME'
  - 'CITY'
  - 'COUNTRY_CODE'
  - 'COUNTRY_NAME'
  - 'DOOR_NUMBER'
  - 'POSTAL_CODE'
  - 'STATE_NAME'
  - 'STREET_NAME'
  - 'ADDRESS_VARIANT'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_common_address: 'OPUS_PARTNER'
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
                    src_object_columns=['ADDRESS_VARIANT'],
                    src_column_map={
                        'stg2_common_address': ['ADDRESS_LINE_1', 'ADDRESS_LINE_2', 'ADDRESS_LINE_3', 'BUILDING_NAME', 'CITY', 'COUNTRY_CODE', 'COUNTRY_NAME', 'DOOR_NUMBER', 'POSTAL_CODE', 'STATE_NAME', 'STREET_NAME', 'ADDRESS_VARIANT']
                    }) }}
