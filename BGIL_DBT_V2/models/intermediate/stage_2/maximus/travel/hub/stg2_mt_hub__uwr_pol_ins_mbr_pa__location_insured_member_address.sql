{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old leg stg2_mt__uwr_pol_ins_mbr_pa.LOCATION_HKEY__INSURED_MEMBER_ADDRESS
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_mbr_pa'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'')"
  PARENT_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
