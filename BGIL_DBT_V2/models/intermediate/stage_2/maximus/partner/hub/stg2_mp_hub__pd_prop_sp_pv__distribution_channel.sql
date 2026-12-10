{{ config(materialized='view') }}
-- stg2 for HUB_DISTRIBUTION_CHANNEL: old leg stg2_mp__pd_prop_sp_pv.DISTRIBUTION_CHANNEL_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "agent_channel"
  PARENT_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (agent_channel)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
