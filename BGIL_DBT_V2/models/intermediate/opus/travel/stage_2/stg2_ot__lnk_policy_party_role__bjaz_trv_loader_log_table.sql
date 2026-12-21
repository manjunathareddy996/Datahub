{{ config(materialized='view') }}
-- stg2 for SAT_LNK_POLICY_PARTY_ROLE (Opus Travel), source BJAZ_TRV_LOADER_LOG_TABLE: multi-active, so no stitch.
-- Unioned with the other sources in union_lnk_policy_party_role; never coalesced. Multi-active key = ROLE_SEQUENCE, PARTY_ROLE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_log_table'
hashed_columns:
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ROLE_SEQUENCE'
      - 'PARTY_ROLE_TYPE'
      - 'PRIMARY_INDICATOR'
      - 'ATTRIBUTION_PERCENTAGE'
      - 'ROLE_EFFECTIVE_DATE'
      - 'ROLE_END_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || ((policynumber)) || '|' || ((premiumpayerid))"
  ROLE_SEQUENCE: "cast(null as varchar)"
  PARTY_ROLE_TYPE: "'premium-payer'"
  PRIMARY_INDICATOR: "cast(null as varchar)"
  ATTRIBUTION_PERCENTAGE: "cast(null as varchar)"
  ROLE_EFFECTIVE_DATE: "cast(null as varchar)"
  ROLE_END_DATE: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_TRV_LOADER_LOG_TABLE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
