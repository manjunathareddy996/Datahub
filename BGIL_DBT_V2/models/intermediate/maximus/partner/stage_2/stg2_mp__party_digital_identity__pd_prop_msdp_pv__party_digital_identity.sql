{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_DIGITAL_IDENTITY (Maximus Partner), source : multi-active, so no stitch.
-- Unioned with the other sources in union_party_digital_identity; never coalesced. Multi-active key = ACTIVE_SEQUENCE_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'unpivot_mp__pd_prop_msdp_pv__party_digital_identity'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACTIVE_SEQUENCE_NUMBER'
      - 'LOGIN_IDENTIFIER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (parent_bk)"
  ACTIVE_SEQUENCE_NUMBER: "ACTIVE_SEQUENCE_NUMBER"
  LOGIN_IDENTIFIER: "LOGIN_IDENTIFIER"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
