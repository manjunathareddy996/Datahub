{{ config(materialized='view') }}
-- stg2 for HUB_DISTRIBUTION_CHANNEL: old leg stg2_mt__clm_clmd_clmap_pv.DISTRIBUTION_CHANNEL_HKEY__INTERMEDIARY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(intermediary_code),'') is not null then 'IMD:' || nullif(trim(intermediary_code), '') end),'')"
  PARENT_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(intermediary_code),'') is not null then 'IMD:' || nullif(trim(intermediary_code), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
