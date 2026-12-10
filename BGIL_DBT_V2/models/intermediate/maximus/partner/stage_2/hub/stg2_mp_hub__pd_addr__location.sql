{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old leg stg2_mp__pd_addr.LOCATION_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_addr'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when coalesce(upper(trim(to_varchar(address1))), upper(trim(to_varchar(address2))), upper(trim(to_varchar(address3))), upper(trim(to_varchar(city))), upper(trim(to_varchar(district))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode))), upper(trim(to_varchar(country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(address1))), ''), coalesce(upper(trim(to_varchar(address2))), ''), coalesce(upper(trim(to_varchar(address3))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(district))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''), coalesce(upper(trim(to_varchar(country))), ''))) end"
  PARENT_NK: "'HUB_LOCATION|' || (case when coalesce(upper(trim(to_varchar(address1))), upper(trim(to_varchar(address2))), upper(trim(to_varchar(address3))), upper(trim(to_varchar(city))), upper(trim(to_varchar(district))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode))), upper(trim(to_varchar(country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(address1))), ''), coalesce(upper(trim(to_varchar(address2))), ''), coalesce(upper(trim(to_varchar(address3))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(district))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''), coalesce(upper(trim(to_varchar(country))), ''))) end)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
