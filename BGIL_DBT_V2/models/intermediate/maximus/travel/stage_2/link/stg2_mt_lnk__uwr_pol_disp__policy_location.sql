{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_LOCATION: old stg2_mt_lk__policy_location (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_disp'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  LOCATION_HKEY: 'LOCATION_NK'
  POLICY_LOCATION_HKEY: 'POLICY_LOCATION_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  LOCATION_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(address),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(district), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pin_code), ''), '')), '####')), '[[:space:]]+', ' '))) end),''))"
  POLICY_LOCATION_NK: "'LNK_POLICY_LOCATION|' || ((nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))) || '|' || ((nullif(trim(case when coalesce(nullif(trim(address),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(district), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pin_code), ''), '')), '####')), '[[:space:]]+', ' '))) end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
