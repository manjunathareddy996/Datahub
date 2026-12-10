{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_ORG_UNIT: old stg2_mt_lk__party_org_unit (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_qpd'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  PARTY_ORG_UNIT_HKEY: 'PARTY_ORG_UNIT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(policy_holder_code),'') is not null then nullif(trim(policy_holder_code), '') end),''))"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (nullif(trim(case when nullif(trim(policy_branch_name),'') is not null then 'ORGUNIT:' || md5(upper(trim(nullif(trim(policy_branch_name), '')))) end),''))"
  PARTY_ORG_UNIT_NK: "'LNK_PARTY_ORG_UNIT|' || ((nullif(trim(case when nullif(trim(policy_holder_code),'') is not null then nullif(trim(policy_holder_code), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(policy_branch_name),'') is not null then 'ORGUNIT:' || md5(upper(trim(nullif(trim(policy_branch_name), '')))) end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
