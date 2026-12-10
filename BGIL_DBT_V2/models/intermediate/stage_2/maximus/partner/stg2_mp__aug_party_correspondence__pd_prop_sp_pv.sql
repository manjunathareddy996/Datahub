{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_CORRESPONDENCE (Maximus Partner), source pd_prop_sp_pv: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_correspondence; never coalesced. Multi-active key = DISPATCH_REFERENCE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DISPATCH_REFERENCE_CK'
      - 'PRINTZONECODE'
      - 'SENDER_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  DISPATCH_REFERENCE_CK: "cast(null as varchar)"
  PRINTZONECODE: "print_zone"
  SENDER_NAME: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!pd_prop_sp_pv'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
