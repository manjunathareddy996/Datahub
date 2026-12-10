{{ config(materialized='view') }}
-- stg2 for LNK_QUOTE_PARTY: old stg2_lnk_quote_party (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  PARTY_HKEY: 'PARTY_NK'
  QUOTE_PARTY_HKEY: 'QUOTE_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || ((quote_no))"
  PARTY_NK: "'HUB_PARTY|' || ((payer_part_id))"
  QUOTE_PARTY_NK: "'LNK_QUOTE_PARTY|' || ((quote_no)) || '|' || ((payer_part_id))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
