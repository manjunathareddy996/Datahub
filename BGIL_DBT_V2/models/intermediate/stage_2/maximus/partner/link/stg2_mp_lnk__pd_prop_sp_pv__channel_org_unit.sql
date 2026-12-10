{{ config(materialized='view') }}
-- stg2 for LNK_CHANNEL_ORG_UNIT: old stg2_mp_lk__channel_org_unit (maximus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  CHANNEL_ORG_UNIT_HKEY: 'CHANNEL_ORG_UNIT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (agent_channel)"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (branch_code)"
  CHANNEL_ORG_UNIT_NK: "'LNK_CHANNEL_ORG_UNIT|' || ((agent_channel)) || '|' || ((branch_code))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
