{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_ORG_UNIT: old stg2_lnk_policy_org_unit (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_log_table'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  POLICY_ORG_UNIT_HKEY: 'POLICY_ORG_UNIT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || ((policynumber))"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || ((locationcode))"
  POLICY_ORG_UNIT_NK: "'LNK_POLICY_ORG_UNIT|' || ((policynumber)) || '|' || ((locationcode))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
