{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old leg stg2_mp__pd_prop_sp_pv.LOCATION_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end"
  PARENT_NK: "'HUB_LOCATION|' || (case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
