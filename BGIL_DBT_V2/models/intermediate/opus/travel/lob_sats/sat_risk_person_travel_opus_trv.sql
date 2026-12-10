{{ config(materialized='incremental') }}
-- AutomateDV sat for RISK_PERSON_TRAVEL_OPUS_TRV (Opus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_ot__risk_person_travel'
src_pk: 'RISK_OBJECT_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'DESTINATION_COUNTRY'
  - 'GEOGRAPHICAL_ZONE'
  - 'PASSPORT_NUMBER'
  - 'TRIP_DURATION'
  - 'TRIP_END_DATE'
  - 'TRIP_START_DATE'
  - 'TRIP_TYPE'
  - 'VISA_TYPE'
  - 'ALTITUDE_LIMIT'
  - 'MODE_OF_TRANSPORT'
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
