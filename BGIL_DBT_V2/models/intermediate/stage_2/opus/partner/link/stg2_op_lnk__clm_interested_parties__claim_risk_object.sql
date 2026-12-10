{{ config(materialized='view') }}
-- stg2 for LNK_CLAIM_RISK_OBJECT: old stg2_link_clm_interested_parties__claim_risk_object (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_op__clm_interested_parties'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  CLAIM_RISK_OBJECT_HKEY: 'CLAIM_RISK_OBJECT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (claim_id)"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (ins_obj_uid)"
  CLAIM_RISK_OBJECT_NK: "'LNK_CLAIM_RISK_OBJECT|' || (claim_id) || '|' || (ins_obj_uid)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
