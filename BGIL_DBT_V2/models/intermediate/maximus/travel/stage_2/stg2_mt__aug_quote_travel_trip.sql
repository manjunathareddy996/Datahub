{{ config(materialized='view') }}
-- stg2 for AUG_QUOTE_TRAVEL_TRIP_MT: single source (NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes QUOTE_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_polp_msp_imsd_inp_pv'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ARRIVAL_COUNTRY'
      - 'ARRIVAL_DATE'
      - 'ARRIVAL_TIME'
      - 'DEPARTURE_AIRPORT_CODE'
      - 'DEPARTURE_COUNTRY'
      - 'DEPARTURE_TIME'
      - 'DESTINATION_CONTINENT'
      - 'DESTINATION_COUNTRY'
      - 'FLIGHT_NUMBER'
      - 'GEOGRAPHICAL_ZONE'
      - 'TRIP_DURATION_TYPE'
      - 'TRIP_START_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  ARRIVAL_COUNTRY: "arrival_country"
  ARRIVAL_DATE: "arrival_date::timestamp_ntz"
  ARRIVAL_TIME: "arrival_time"
  DEPARTURE_AIRPORT_CODE: "departure_airport_code"
  DEPARTURE_COUNTRY: "departure_country"
  DEPARTURE_TIME: "departure_time"
  DESTINATION_CONTINENT: "destination_continent"
  DESTINATION_COUNTRY: "destination_country"
  FLIGHT_NUMBER: "flight_no"
  GEOGRAPHICAL_ZONE: "geographical_coverage"
  TRIP_DURATION_TYPE: "duration_type"
  TRIP_START_DATE: "departure_date::timestamp_ntz"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
