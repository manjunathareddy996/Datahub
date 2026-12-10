{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_PARTY: old stg2_mp_lk__policy_party (maximus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  PARTY_HKEY: 'PARTY_NK'
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (pa_policy)"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || ((pa_policy)) || '|' || ((bagic_employee_code))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
