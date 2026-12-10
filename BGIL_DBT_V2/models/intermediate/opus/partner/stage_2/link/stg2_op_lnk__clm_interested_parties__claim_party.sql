{{ config(materialized='view') }}
-- stg2 for LNK_CLAIM_PARTY: old stg2_link_clm_interested_parties__claim_party (opus_partner); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_op__clm_interested_parties'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  PARTY_HKEY: 'PARTY_NK'
  CLAIM_PARTY_HKEY: 'CLAIM_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || claim_id"
  PARTY_NK: "'HUB_PARTY|' || part_id"
  CLAIM_PARTY_NK: "'LNK_CLAIM_PARTY|' || claim_id || '|' || part_id"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
