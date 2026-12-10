{{ config(materialized='view') }}
-- stg2 for AUG_RISK_TRAVEL_TRIP_ITINERARY_MT: hashes RISK_OBJECT_HKEY and HASHDIFF on the stitched row (stitch_aug_risk_travel_trip_itinerary_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_risk_travel_trip_itinerary_mt'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ARRIVAL_DATE'
      - 'ARRIVAL_TIME'
      - 'DEPARTURE_AIRPORT_CODE'
      - 'DEPARTURE_COUNTRY'
      - 'DEPARTURE_TIME'
      - 'FLIGHT_NUMBER'
      - 'ONWARD_OR_RETURN_INDICATOR'
      - 'PNR_NUMBER'
      - 'TRAVEL_DATE'
      - 'TRIP_NUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
