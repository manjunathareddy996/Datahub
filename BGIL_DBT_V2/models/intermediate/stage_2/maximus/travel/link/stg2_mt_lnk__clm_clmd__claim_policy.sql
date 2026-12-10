{{ config(materialized='view') }}
-- stg2 for LNK_CLAIM_POLICY: old stg2_mt_lk__claim_policy (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mt__clm_clmd'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  POLICY_HKEY: 'POLICY_NK'
  CLAIM_POLICY_HKEY: 'CLAIM_POLICY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),''))"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when nullif(trim(policyno),'') is not null then nullif(trim(policyno), '') end),''))"
  CLAIM_POLICY_NK: "'LNK_CLAIM_POLICY|' || ((nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(policyno),'') is not null then nullif(trim(policyno), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
