{{ config(materialized='view') }}
-- stg2 for AUG_POLICY_TRAVEL_TERMS_MT: single source (NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes POLICY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_polp_sp_pv'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BAGGAGE_TRACKING_SERVICE_INDICATOR'
      - 'COVER_HOURS_COUNT'
      - 'CRUISE_DAYS_COUNT'
      - 'CRUISE_SEGMENT_INDICATOR'
      - 'MAXIMUM_TRIP_ALTITUDE'
      - 'MODE_OF_TRANSPORT'
      - 'MULTIPLE_DESTINATION_CITY_INDICATOR'
      - 'TRIP_DESTINATION_COUNTRY'
      - 'TRIP_DESTINATION_DETAILS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  BAGGAGE_TRACKING_SERVICE_INDICATOR: "baggage_tracking_service_applicable"
  COVER_HOURS_COUNT: "hours_covered"
  CRUISE_DAYS_COUNT: "cruise_days"
  CRUISE_SEGMENT_INDICATOR: "cruise"
  MAXIMUM_TRIP_ALTITUDE: "altitude"
  MODE_OF_TRANSPORT: "mode_of_transport"
  MULTIPLE_DESTINATION_CITY_INDICATOR: "multiple_city"
  TRIP_DESTINATION_COUNTRY: "country"
  TRIP_DESTINATION_DETAILS: "destination_details"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
