{{ config(materialized='view') }}
-- stg2 for LNK_RISK_OBJECT_LOCATION: old stg2_lnk_risk_object_location (opus_travel); link-key parts reordered to the fixed order; old filter folded into the link key: replace(coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, ''), '|', '') <
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_log_table'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  LOCATION_HKEY: 'LOCATION_NK'
  RISK_OBJECT_LOCATION_HKEY: 'RISK_OBJECT_LOCATION_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || ((policynumber))"
  LOCATION_NK: "'HUB_LOCATION|' || ((coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, '')))"
  RISK_OBJECT_LOCATION_NK: "case when replace(coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, ''), '|', '') <> '' then 'LNK_RISK_OBJECT_LOCATION|' || (policynumber) || '|' || (coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, '')) end"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
