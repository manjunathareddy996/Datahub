{{ config(materialized='incremental') }}
-- Merged SAT_RISK_PERSON_TRAVEL: one active row per RISK_OBJECT_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on RISK_OBJECT_SYSTEM_HKEY = hash(RISK_OBJECT_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). RISK_OBJECT_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_risk_person_travel, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_risk_person_travel'
src_pk: 'RISK_OBJECT_SYSTEM_HKEY'
src_extra_columns:
  - 'RISK_OBJECT_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ALTITUDE_LIMIT'
  - 'ARRIVAL_COUNTRY'
  - 'ARRIVAL_DATE'
  - 'ARRIVAL_TIME'
  - 'COVER_TRIP_TYPE'
  - 'DEPARTURE_AIRPORT_CODE'
  - 'DEPARTURE_COUNTRY'
  - 'DEPARTURE_TIME'
  - 'DESTINATION_CONTINENT'
  - 'DESTINATION_COUNTRY'
  - 'FLIGHT_ITINERARY_DETAIL'
  - 'FLIGHT_NUMBER'
  - 'GEOGRAPHICAL_ZONE'
  - 'GUIDED_TOUR_INDICATOR'
  - 'MODE_OF_TRANSPORT'
  - 'OVERSEAS_STAY_DAYS'
  - 'PASSPORT_NUMBER'
  - 'PLAN_NAME'
  - 'PRIORITY_MEMBER_INDICATOR'
  - 'RISK_COVER_EXPIRY_DATE'
  - 'RISK_COVER_INCEPTION_DATE'
  - 'RISK_PLAN_CODE'
  - 'STANDARD_RISK_INDICATOR'
  - 'TRIP_COVERAGE_BASIS'
  - 'TRIP_DESCRIPTION'
  - 'TRIP_DURATION'
  - 'TRIP_DURATION_TYPE'
  - 'TRIP_END_DATE'
  - 'TRIP_ORIGIN_PLACE'
  - 'TRIP_START_DATE'
  - 'TRIP_TYPE'
  - 'UHC_CODE'
  - 'VISA_APPLICATION_NUMBER'
  - 'VISA_TYPE'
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
