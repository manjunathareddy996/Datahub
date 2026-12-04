-- automate_dv.stage() for SAT_COMMON_ADDRESS, read off central view stitch_motor__v07_location.
-- The key is NULL wherever this satellite has no payload: sat() takes no filter, and it skips a NULL key.
{{ config(materialized='view') }}

{%- set yaml_metadata -%}
source_model: 'stitch_motor__v07_location'
hashed_columns:
  LOCATION_HKEY: 'LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_LINE_1'
      - 'ADDRESS_LINE_2'
      - 'ADDRESS_LINE_3'
      - 'CARE_OF_NAME'
      - 'CITY'
      - 'COUNTRY_CODE'
      - 'COUNTRY_NAME'
      - 'LANDMARK'
      - 'LOCALITY'
      - 'POSTAL_CODE'
      - 'POST_OFFICE_NAME'
      - 'STATE_CODE'
      - 'STATE_NAME'
      - 'STREET_NAME'
derived_columns:
  LOCATION_NK: "case when coalesce(COMMON_ADDRESS__ADDRESS_LINE_1, COMMON_ADDRESS__ADDRESS_LINE_2, COMMON_ADDRESS__ADDRESS_LINE_3, COMMON_ADDRESS__CARE_OF_NAME, COMMON_ADDRESS__CITY, COMMON_ADDRESS__COUNTRY_CODE, COMMON_ADDRESS__COUNTRY_NAME, COMMON_ADDRESS__LANDMARK, COMMON_ADDRESS__LOCALITY, COMMON_ADDRESS__POSTAL_CODE, COMMON_ADDRESS__POST_OFFICE_NAME, COMMON_ADDRESS__STATE_CODE, COMMON_ADDRESS__STATE_NAME, COMMON_ADDRESS__STREET_NAME) is not null then 'HUB_LOCATION|' || LOCATION_BK end"
  ADDRESS_LINE_1: 'COMMON_ADDRESS__ADDRESS_LINE_1'
  ADDRESS_LINE_2: 'COMMON_ADDRESS__ADDRESS_LINE_2'
  ADDRESS_LINE_3: 'COMMON_ADDRESS__ADDRESS_LINE_3'
  ADDRESS: "IFF(COMMON_ADDRESS__ADDRESS_LINE_1 IS NULL AND COMMON_ADDRESS__ADDRESS_LINE_2 IS NULL AND COMMON_ADDRESS__ADDRESS_LINE_3 IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT('stitch_motor__v07_location', ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(COMMON_ADDRESS__ADDRESS_LINE_1, COMMON_ADDRESS__ADDRESS_LINE_2, COMMON_ADDRESS__ADDRESS_LINE_3), ', '))))"
  CARE_OF_NAME: 'COMMON_ADDRESS__CARE_OF_NAME'
  CITY: 'COMMON_ADDRESS__CITY'
  COUNTRY_CODE: 'COMMON_ADDRESS__COUNTRY_CODE'
  COUNTRY_NAME: 'COMMON_ADDRESS__COUNTRY_NAME'
  LANDMARK: 'COMMON_ADDRESS__LANDMARK'
  LOCALITY: 'COMMON_ADDRESS__LOCALITY'
  POSTAL_CODE: 'COMMON_ADDRESS__POSTAL_CODE'
  POST_OFFICE_NAME: 'COMMON_ADDRESS__POST_OFFICE_NAME'
  STATE_CODE: 'COMMON_ADDRESS__STATE_CODE'
  STATE_NAME: 'COMMON_ADDRESS__STATE_NAME'
  STREET_NAME: 'COMMON_ADDRESS__STREET_NAME'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_stitch_motor__v07_location'
  SOURCE_SYSTEM: '!OPUS_MOTOR'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
