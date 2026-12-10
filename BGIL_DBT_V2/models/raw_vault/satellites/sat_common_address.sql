{{ config(materialized='incremental') }}
-- Merged SAT_COMMON_ADDRESS: one active row per LOCATION_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on LOCATION_SYSTEM_HKEY = hash(LOCATION_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). LOCATION_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_common_address, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_common_address'
src_pk: 'LOCATION_SYSTEM_HKEY'
src_extra_columns:
  - 'LOCATION_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADDRESS'
  - 'ADDRESS_TYPE_CODE'
  - 'BUILDING_NAME'
  - 'CARE_OF_NAME'
  - 'CITY'
  - 'COUNTRY_CODE'
  - 'COUNTRY_NAME'
  - 'DISTRICT'
  - 'DOOR_NUMBER'
  - 'FULL_ADDRESS_TEXT'
  - 'LANDMARK'
  - 'LOCALITY'
  - 'POSTAL_CODE'
  - 'POST_OFFICE_NAME'
  - 'STATE_CODE'
  - 'STATE_NAME'
  - 'STREET_NAME'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
