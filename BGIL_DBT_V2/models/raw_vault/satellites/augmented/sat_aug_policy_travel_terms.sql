{{ config(materialized='incremental') }}
-- Merged SAT_AUG_POLICY_TRAVEL_TERMS: one active row per POLICY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_policy_travel_terms, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_policy_travel_terms'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BAGGAGE_TRACKING_SERVICE_INDICATOR'
  - 'COVER_HOURS_COUNT'
  - 'CRUISE_DAYS_COUNT'
  - 'CRUISE_SEGMENT_INDICATOR'
  - 'MAXIMUM_TRIP_ALTITUDE'
  - 'MODE_OF_TRANSPORT'
  - 'MULTIPLE_DESTINATION_CITY_INDICATOR'
  - 'TRIP_DESTINATION_COUNTRY'
  - 'TRIP_DESTINATION_DETAILS'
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
