{{ config(materialized='view') }}
-- stg2 for LNK_PROPOSAL_PARTY: old stg2_lnk_proposal_party (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  PROPOSAL_HKEY: 'PROPOSAL_NK'
  PARTY_HKEY: 'PARTY_NK'
  PROPOSAL_PARTY_HKEY: 'PROPOSAL_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PROPOSAL_NK: "'HUB_PROPOSAL|' || ((travel_req_no))"
  PARTY_NK: "'HUB_PARTY|' || ((payer_part_id))"
  PROPOSAL_PARTY_NK: "'LNK_PROPOSAL_PARTY|' || ((travel_req_no)) || '|' || ((payer_part_id))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
