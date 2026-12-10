{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old leg stg2_mt__clm_clmd_clmrsk_rska_properties_pv.LOCATION_HKEY__CLAIM_LOSS_LOCATION
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(location),''), nullif(trim(city_name),''), nullif(trim(country_of_loss),'')) is not null then md5(upper(regexp_replace(trim(upper(nullif(trim(coalesce(nullif(trim(location), ''), '') || '|' || coalesce(nullif(trim(city_name), ''), '') || '|' || coalesce(nullif(trim(country_of_loss), ''), '')), '||'))), '[[:space:]]+', ' '))) end),'')"
  PARENT_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(location),''), nullif(trim(city_name),''), nullif(trim(country_of_loss),'')) is not null then md5(upper(regexp_replace(trim(upper(nullif(trim(coalesce(nullif(trim(location), ''), '') || '|' || coalesce(nullif(trim(city_name), ''), '') || '|' || coalesce(nullif(trim(country_of_loss), ''), '')), '||'))), '[[:space:]]+', ' '))) end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
