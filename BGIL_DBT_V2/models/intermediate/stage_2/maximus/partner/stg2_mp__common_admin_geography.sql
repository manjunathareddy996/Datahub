{{ config(materialized='view') }}
-- stg2 for COMMON_ADMIN_GEOGRAPHY_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes LOCATION_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  LOCATION_HKEY: 'LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CITYCLASSCODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end"
  LOCATION_NK: "'HUB_LOCATION|' || (case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end)"
  CITYCLASSCODE: "city_class"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
