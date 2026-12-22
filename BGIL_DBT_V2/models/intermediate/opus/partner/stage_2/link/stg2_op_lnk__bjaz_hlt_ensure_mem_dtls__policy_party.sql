{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_PARTY: old stg2_link_bjaz_hlt_ensure_mem_dtls__policy_party (opus_partner); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg keyed on the policy number, the same key HUB_POLICY is built on (hub_policy_ref from stage_policy__bjaz_hlt_ensure_mem_dtls); it was contract_id.
{%- set yaml_metadata -%}
source_model: 'stage_policy__bjaz_hlt_ensure_mem_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  PARTY_HKEY: 'PARTY_NK'
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || hub_policy_ref"
  PARTY_NK: "'HUB_PARTY|' || partner_id"
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || hub_policy_ref || '|' || partner_id"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
