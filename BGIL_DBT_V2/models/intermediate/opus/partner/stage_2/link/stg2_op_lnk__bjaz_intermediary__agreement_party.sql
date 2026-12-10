{{ config(materialized='view') }}
-- stg2 for LNK_AGREEMENT_PARTY: old stg2_link_bjaz_intermediary__agreement_party (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_intermediary'
hashed_columns:
  AGREEMENT_HKEY: 'AGREEMENT_NK'
  PARTY_HKEY: 'PARTY_NK'
  AGREEMENT_PARTY_HKEY: 'AGREEMENT_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  AGREEMENT_NK: "'HUB_AGREEMENT|' || (intermediary_id)"
  PARTY_NK: "'HUB_PARTY|' || partner_id"
  AGREEMENT_PARTY_NK: "'LNK_AGREEMENT_PARTY|' || (intermediary_id) || '|' || (partner_id)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
