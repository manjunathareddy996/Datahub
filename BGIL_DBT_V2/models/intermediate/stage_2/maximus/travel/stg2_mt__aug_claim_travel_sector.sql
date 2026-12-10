{{ config(materialized='view') }}
-- stg2 for AUG_CLAIM_TRAVEL_SECTOR_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes CLAIM_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACTUAL_DEPARTURE_DATE'
      - 'ACTUAL_DEPARTURE_TIME'
      - 'AIRLINE_NAME'
      - 'CONNECTING_FLIGHT_NUMBER'
      - 'FLIGHT_DELAY_DURATION'
      - 'FLIGHT_NAME'
      - 'FLIGHT_NUMBER'
      - 'MODE_OF_TRAVEL'
      - 'ORIGINALLY_SCHEDULED_TRAVEL_DATE'
      - 'RESCHEDULED_DEPARTURE_DATE'
      - 'RESCHEDULED_TRAVEL_CLASS'
      - 'SCHEDULED_ARRIVAL_DATE'
      - 'SCHEDULED_ARRIVAL_TIME'
      - 'SCHEDULED_DEPARTURE_DATE'
      - 'SCHEDULED_DEPARTURE_TIME'
      - 'TYPE_OF_TRANSPORT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  ACTUAL_DEPARTURE_DATE: "actual_flight_date::timestamp_ntz"
  ACTUAL_DEPARTURE_TIME: "actual_flight_time"
  AIRLINE_NAME: "airlines_name"
  CONNECTING_FLIGHT_NUMBER: "connecting_flight_number"
  FLIGHT_DELAY_DURATION: "flight_delay"
  FLIGHT_NAME: "flight_name"
  FLIGHT_NUMBER: "flight_number"
  MODE_OF_TRAVEL: "mode_of_travel"
  ORIGINALLY_SCHEDULED_TRAVEL_DATE: "original_date::timestamp_ntz"
  RESCHEDULED_DEPARTURE_DATE: "rescheduled_date::timestamp_ntz"
  RESCHEDULED_TRAVEL_CLASS: "rescheduled_flight_class"
  SCHEDULED_ARRIVAL_DATE: "flight_end_date::timestamp_ntz"
  SCHEDULED_ARRIVAL_TIME: "flight_end_time"
  SCHEDULED_DEPARTURE_DATE: "flight_date::timestamp_ntz"
  SCHEDULED_DEPARTURE_TIME: "flight_time"
  TYPE_OF_TRANSPORT: "type_of_transport"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
