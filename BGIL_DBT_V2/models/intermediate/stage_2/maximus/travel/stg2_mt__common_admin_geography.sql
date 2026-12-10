{{ config(materialized='view') }}
-- stg2 for COMMON_ADMIN_GEOGRAPHY_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes LOCATION_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
hashed_columns:
  LOCATION_HKEY: 'LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COUNTRY_CODE'
      - 'STATE_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), nullif(trim(customer_location_by_district),''), nullif(trim(customer_location_by_tehsil),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(customer_location_by_state), ''), '') || '|' || coalesce(nullif(trim(customer_location_by_district), ''), '') || '|' || coalesce(nullif(trim(customer_location_by_tehsil), ''), '')), '||')), '[[:space:]]+', ' '))) end),'')"
  LOCATION_NK: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), nullif(trim(customer_location_by_district),''), nullif(trim(customer_location_by_tehsil),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(customer_location_by_state), ''), '') || '|' || coalesce(nullif(trim(customer_location_by_district), ''), '') || '|' || coalesce(nullif(trim(customer_location_by_tehsil), ''), '')), '||')), '[[:space:]]+', ' '))) end),''))"
  COUNTRY_CODE: "stored_country_code"
  STATE_CODE: "stored_state_code"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
