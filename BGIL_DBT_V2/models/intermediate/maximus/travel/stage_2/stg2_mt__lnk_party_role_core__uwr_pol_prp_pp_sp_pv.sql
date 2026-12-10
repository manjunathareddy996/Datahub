{{ config(materialized='view') }}
-- stg2 for SAT_LNK_PARTY_ROLE_CORE (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_lnk_party_role_core; never coalesced. Multi-active key = ROLE_CODE, ROLE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_prp_pp_sp_pv__sat_lnk_party_role_core'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ROLE_CODE'
      - 'ROLE_SEQUENCE'
      - 'ROLESTATUS'
      - 'ROLE_END_DATE'
      - 'ROLE_START_DATE'
      - 'ROLE_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (PARTY_BK__PROPOSER)"
  ROLE_CODE: "ROLE_CODE"
  ROLE_SEQUENCE: "ROLE_SEQUENCE"
  ROLESTATUS: "cast(null as varchar)"
  ROLE_END_DATE: "cast(null as varchar)"
  ROLE_START_DATE: "cast(null as varchar)"
  ROLE_TYPE: "ROLE_TYPE"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
