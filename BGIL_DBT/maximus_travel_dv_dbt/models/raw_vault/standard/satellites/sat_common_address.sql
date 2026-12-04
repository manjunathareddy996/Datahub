{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_COMMON_ADDRESS.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- src_pk, grain and src_cdk are the SIBLING's exactly (BUILD_RULES 7.2 / 7.7). The
-- sibling builds this satellite on its standard track; where this map asks for a grain
-- the sibling does not carry, the SIBLING WINS and the difference is a modeller item
-- in the build report -- it is not resolved here.

-- Source: satfeed_mt_sat_common_address, which now STITCHES the 15 feeders (stitch_incremental)
-- into one row per LOCATION_HKEY instead of a UNION ALL; converted automate_dv.sat -> sat_multi_source.
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mt_sat_common_address'
src_pk: 'LOCATION_HKEY'
src_payload:
  - 'ADDRESS_LINE_1'
  - 'ADDRESS_LINE_2'
  - 'ADDRESS_LINE_3'
  - 'ADDRESS_TYPE_CODE'
  - 'CARE_OF_NAME'
  - 'CITY'
  - 'COUNTRY_CODE'
  - 'COUNTRY_NAME'
  - 'DISTRICT'
  - 'LANDMARK'
  - 'LOCALITY'
  - 'POSTAL_CODE'
  - 'POST_OFFICE_NAME'
  - 'STATE_CODE'
  - 'STATE_NAME'
  - 'STREET_NAME'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mt_sat_common_address: 'MAXIMUS_TRAVEL'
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
                        'satfeed_mt_sat_common_address': ['ADDRESS_LINE_1', 'ADDRESS_LINE_2', 'ADDRESS_LINE_3', 'ADDRESS_TYPE_CODE', 'CARE_OF_NAME', 'CITY', 'COUNTRY_CODE', 'COUNTRY_NAME', 'DISTRICT', 'LANDMARK', 'LOCALITY', 'POSTAL_CODE', 'POST_OFFICE_NAME', 'STATE_CODE', 'STATE_NAME', 'STREET_NAME']
                    }) }}
