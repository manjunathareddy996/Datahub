{{ config(materialized='view') }}
-- stg2 for HUB_RISK_OBJECT: old leg stg2_mt__uwr_pol_polp_msp_msd_prop_pv.RISK_OBJECT_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_polp_msp_msd_prop_pv'
hashed_columns:
  RISK_OBJECT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(pnr),''), nullif(trim(trip_no),'')) is not null then 'TRIP:' || coalesce(nullif(trim(pnr), ''), nullif(trim(trip_no), '')) end),'')"
  PARENT_NK: "'HUB_RISK_OBJECT|' || (nullif(trim(case when coalesce(nullif(trim(pnr),''), nullif(trim(trip_no),'')) is not null then 'TRIP:' || coalesce(nullif(trim(pnr), ''), nullif(trim(trip_no), '')) end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
