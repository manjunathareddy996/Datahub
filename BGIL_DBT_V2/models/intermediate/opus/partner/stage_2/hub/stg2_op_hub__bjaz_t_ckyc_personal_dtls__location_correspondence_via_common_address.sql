{{ config(materialized='view') }}
-- stg2 for HUB_LOCATION: old stg2_common_address via stitch_common_address source OPUS_PARTNER_BJAZ_T_CKYC_PERSONAL_DTLS
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_t_ckyc_personal_dtls'
hashed_columns:
  LOCATION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when nullif(upper(trim(to_varchar(corres_city))), '') is not null or nullif(upper(trim(to_varchar(corres_country))), '') is not null or nullif(upper(trim(to_varchar(corres_line1))), '') is not null or nullif(upper(trim(to_varchar(corres_line2))), '') is not null or nullif(upper(trim(to_varchar(corres_line3))), '') is not null or nullif(upper(trim(to_varchar(corres_pin))), '') is not null or nullif(upper(trim(to_varchar(corres_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(corres_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_country))), ''), '') end"
  PARENT_NK: "'HUB_LOCATION|' || (case when nullif(upper(trim(to_varchar(corres_city))), '') is not null or nullif(upper(trim(to_varchar(corres_country))), '') is not null or nullif(upper(trim(to_varchar(corres_line1))), '') is not null or nullif(upper(trim(to_varchar(corres_line2))), '') is not null or nullif(upper(trim(to_varchar(corres_line3))), '') is not null or nullif(upper(trim(to_varchar(corres_pin))), '') is not null or nullif(upper(trim(to_varchar(corres_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(corres_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_country))), ''), '') end)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
