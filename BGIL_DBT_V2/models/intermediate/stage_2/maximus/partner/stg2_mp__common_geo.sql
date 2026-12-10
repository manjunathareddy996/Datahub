{{ config(materialized='view') }}
-- stg2 for COMMON_GEO_MP: hashes LOCATION_HKEY and HASHDIFF on the stitched row (stitch_common_geo_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_common_geo_mp'
hashed_columns:
  LOCATION_HKEY: 'LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'LATITUDE'
      - 'LONGITUDE'
      - 'REGION_CODE'
      - 'REGION_NAME'
      - 'ALTITUDE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  LOCATION_NK: "'HUB_LOCATION|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
