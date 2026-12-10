{{ config(materialized='view') }}
-- stg2 for LNK_RISK_OBJECT_PARTY: old stg2_link_clm_interested_parties__risk_object_party (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_op__clm_interested_parties'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  PARTY_HKEY: 'PARTY_NK'
  RISK_OBJECT_PARTY_HKEY: 'RISK_OBJECT_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (ins_obj_uid)"
  PARTY_NK: "'HUB_PARTY|' || part_id"
  RISK_OBJECT_PARTY_NK: "'LNK_RISK_OBJECT_PARTY|' || (ins_obj_uid) || '|' || (part_id)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
