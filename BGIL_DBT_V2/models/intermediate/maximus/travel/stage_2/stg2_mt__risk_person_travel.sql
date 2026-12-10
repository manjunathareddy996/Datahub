{{ config(materialized='view') }}
-- stg2 for RISK_PERSON_TRAVEL_MT: hashes RISK_OBJECT_HKEY and HASHDIFF on the stitched row (stitch_risk_person_travel_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_risk_person_travel_mt'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DESTINATION_COUNTRY'
      - 'GEOGRAPHICAL_ZONE'
      - 'TRIP_DURATION'
      - 'TRIP_END_DATE'
      - 'TRIP_START_DATE'
      - 'TRIP_TYPE'
      - 'ARRIVAL_COUNTRY'
      - 'ARRIVAL_DATE'
      - 'ARRIVAL_TIME'
      - 'COVER_TRIP_TYPE'
      - 'DEPARTURE_AIRPORT_CODE'
      - 'DEPARTURE_COUNTRY'
      - 'DEPARTURE_TIME'
      - 'DESTINATION_CONTINENT'
      - 'FLIGHT_ITINERARY_DETAIL'
      - 'FLIGHT_NUMBER'
      - 'GUIDED_TOUR_INDICATOR'
      - 'OVERSEAS_STAY_DAYS'
      - 'PLAN_NAME'
      - 'PRIORITY_MEMBER_INDICATOR'
      - 'RISK_COVER_EXPIRY_DATE'
      - 'RISK_COVER_INCEPTION_DATE'
      - 'RISK_PLAN_CODE'
      - 'STANDARD_RISK_INDICATOR'
      - 'TRIP_COVERAGE_BASIS'
      - 'TRIP_DESCRIPTION'
      - 'TRIP_DURATION_TYPE'
      - 'TRIP_ORIGIN_PLACE'
      - 'UHC_CODE'
      - 'VISA_APPLICATION_NUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
