{{ config(materialized='view') }}
-- stg2 for LNK_ORG_UNIT_LOCATION: old stg2_mt_lk__org_unit_location (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_off_oa'
hashed_columns:
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  LOCATION_HKEY: 'LOCATION_NK'
  ORG_UNIT_LOCATION_HKEY: 'ORG_UNIT_LOCATION_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (nullif(trim(case when nullif(trim(w0_office_code),'') is not null then 'ORGUNIT:' || nullif(trim(w0_office_code), '') end),''))"
  LOCATION_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''))"
  ORG_UNIT_LOCATION_NK: "'LNK_ORG_UNIT_LOCATION|' || (nullif(trim(case when nullif(trim(w0_office_code),'') is not null then 'ORGUNIT:' || nullif(trim(w0_office_code), '') end),'')) || '|' || (nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
