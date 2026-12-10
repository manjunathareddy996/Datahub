{{ config(materialized='incremental') }}
-- AutomateDV sat for RISK_PERSON_TRAVEL_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__risk_person_travel'
src_pk: 'RISK_OBJECT_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
