{{ config(materialized='view') }}
-- stg2 for LNK_CHANNEL_ORG_UNIT: old stg2_mt_lk__channel_org_unit (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_polp_rl_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  CHANNEL_ORG_UNIT_HKEY: 'CHANNEL_ORG_UNIT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(imd_code),'') is not null then nullif(trim(imd_code), '') end),''))"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (nullif(trim(case when nullif(trim(branch_code),'') is not null then nullif(trim(branch_code), '') end),''))"
  CHANNEL_ORG_UNIT_NK: "'LNK_CHANNEL_ORG_UNIT|' || ((nullif(trim(case when nullif(trim(imd_code),'') is not null then nullif(trim(imd_code), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(branch_code),'') is not null then nullif(trim(branch_code), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
