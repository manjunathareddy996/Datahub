{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old leg stg2_mt__uwr_qpd_rskl.LOCATION_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(addr1),''), nullif(trim(addr2),''), nullif(trim(addr3),''), nullif(trim(city_code),''), nullif(trim(state_code),''), nullif(trim(postal_code),''), nullif(trim(country_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(addr1), ''), '') || '#' || coalesce(nullif(trim(addr2), ''), '') || '#' || coalesce(nullif(trim(addr3), ''), '') || '#' || coalesce(nullif(trim(city_code), ''), '') || '#' || coalesce(nullif(trim(state_code), ''), '') || '#' || coalesce(nullif(trim(postal_code), ''), '') || '#' || coalesce(nullif(trim(country_code), ''), '')), '######')), '[[:space:]]+', ' '))) end),'')"
  PARENT_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(addr1),''), nullif(trim(addr2),''), nullif(trim(addr3),''), nullif(trim(city_code),''), nullif(trim(state_code),''), nullif(trim(postal_code),''), nullif(trim(country_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(addr1), ''), '') || '#' || coalesce(nullif(trim(addr2), ''), '') || '#' || coalesce(nullif(trim(addr3), ''), '') || '#' || coalesce(nullif(trim(city_code), ''), '') || '#' || coalesce(nullif(trim(state_code), ''), '') || '#' || coalesce(nullif(trim(postal_code), ''), '') || '#' || coalesce(nullif(trim(country_code), ''), '')), '######')), '[[:space:]]+', ' '))) end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
