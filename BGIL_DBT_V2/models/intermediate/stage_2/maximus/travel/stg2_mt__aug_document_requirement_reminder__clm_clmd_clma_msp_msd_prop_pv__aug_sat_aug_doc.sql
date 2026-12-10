{{ config(materialized='view') }}
-- stg2 for SAT_AUG_DOCUMENT_REQUIREMENT_REMINDER (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_document_requirement_reminder; never coalesced. Multi-active key = REMINDER_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clma_msp_msd_prop_pv__aug_sat_aug_document_requirement_reminder'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'REMINDER_SEQUENCE'
      - 'REMINDER_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (DOCUMENT_BK__CLAIM_INWARD_DOCUMENT_SET)"
  REMINDER_SEQUENCE: "REMINDER_SEQUENCE"
  REMINDER_DATE: "REMINDER_DATE::timestamp_ntz"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
