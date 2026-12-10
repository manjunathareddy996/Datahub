{{ config(materialized='view') }}
-- stg2 for SAT_AUG_CLAIM_EXCLUSION_APPLIED (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_claim_exclusion_applied; never coalesced. Multi-active key = EXCLUSION_SET_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmap_pv__aug_sat_aug_claim_exclusion_applied'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EXCLUSION_SET_CODE'
      - 'EXCLUSION_DETAIL_TEXT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (CLAIM_BK)"
  EXCLUSION_SET_CODE: "EXCLUSION_SET_CODE"
  EXCLUSION_DETAIL_TEXT: "EXCLUSION_DETAIL_TEXT"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
