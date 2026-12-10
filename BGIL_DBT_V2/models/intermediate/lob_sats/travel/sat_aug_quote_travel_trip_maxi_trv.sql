{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_QUOTE_TRAVEL_TRIP_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_quote_travel_trip'
src_pk: 'QUOTE_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
