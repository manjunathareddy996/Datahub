{{ config(materialized='view') }}
-- stg2 for SAT_LNK_PARTY_ROLE_CORE (Opus Partner), source BJAZ_T_CKYC_REL_PERSION_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_lnk_party_role_core; never coalesced. Multi-active key = ROLE_CODE, ROLE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_t_ckyc_rel_persion_dtls'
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
  PARTY_NK: "'HUB_PARTY|' || (nullif('CKYC:' || upper(trim(coalesce(ckyc_no,''))), 'CKYC:'))"
  ROLE_CODE: "coalesce(nullif(trim(to_varchar(rel_type)), ''), '~')"
  ROLE_SEQUENCE: "coalesce(nullif(trim(to_varchar(sequence_no)), ''), '~')"
  ROLESTATUS: "add_del_flag"
  ROLE_END_DATE: "cast(null as varchar)"
  ROLE_START_DATE: "cast(null as varchar)"
  ROLE_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_T_CKYC_REL_PERSION_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
