{{ config(materialized='view') }}
-- stg2 for LNK_RISK_OBJECT_LOCATION: old stg2_mt_lk__risk_object_location (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  LOCATION_HKEY: 'LOCATION_NK'
  RISK_OBJECT_LOCATION_HKEY: 'RISK_OBJECT_LOCATION_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),''))"
  LOCATION_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(addr1),''), nullif(trim(addr2),''), nullif(trim(addr3),''), nullif(trim(city_code),''), nullif(trim(state_code),''), nullif(trim(postal_code),''), nullif(trim(country_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(addr1), ''), '') || '#' || coalesce(nullif(trim(addr2), ''), '') || '#' || coalesce(nullif(trim(addr3), ''), '') || '#' || coalesce(nullif(trim(city_code), ''), '') || '#' || coalesce(nullif(trim(state_code), ''), '') || '#' || coalesce(nullif(trim(postal_code), ''), '') || '#' || coalesce(nullif(trim(country_code), ''), '')), '######')), '[[:space:]]+', ' '))) end),''))"
  RISK_OBJECT_LOCATION_NK: "'LNK_RISK_OBJECT_LOCATION|' || ((nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),''))) || '|' || ((nullif(trim(case when coalesce(nullif(trim(addr1),''), nullif(trim(addr2),''), nullif(trim(addr3),''), nullif(trim(city_code),''), nullif(trim(state_code),''), nullif(trim(postal_code),''), nullif(trim(country_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(addr1), ''), '') || '#' || coalesce(nullif(trim(addr2), ''), '') || '#' || coalesce(nullif(trim(addr3), ''), '') || '#' || coalesce(nullif(trim(city_code), ''), '') || '#' || coalesce(nullif(trim(state_code), ''), '') || '#' || coalesce(nullif(trim(postal_code), ''), '') || '#' || coalesce(nullif(trim(country_code), ''), '')), '######')), '[[:space:]]+', ' '))) end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
