{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_NOTE (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_note; never coalesced. Multi-active key = NOTE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmrsk_rska_properties_pv__sat_claim_note'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'NOTE_SEQUENCE'
      - 'ACTION_TAKEN'
      - 'NOTE_TEXT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (CLAIM_BK)"
  NOTE_SEQUENCE: "NOTE_SEQUENCE"
  ACTION_TAKEN: "ACTION_TAKEN"
  NOTE_TEXT: "NOTE_TEXT"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
