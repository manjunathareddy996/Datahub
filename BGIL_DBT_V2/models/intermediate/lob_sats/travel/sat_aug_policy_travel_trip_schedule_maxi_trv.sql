{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_POLICY_TRAVEL_TRIP_SCHEDULE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_policy_travel_trip_schedule'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'PASSENGER_NAME_RECORD'
  - 'TRIP_COVER_PERIOD'
  - 'TRIP_DURATION_DAYS'
  - 'TRIP_END_DATE'
  - 'TRIP_LEG_DIRECTION'
  - 'TRIP_SEQUENCE_NUMBER'
  - 'TRIP_START_DATE'
  - 'TRIP_TYPE_ON_COVER'
  - 'TRIP_TYPE_ON_TRIP_CALCULATOR'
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
