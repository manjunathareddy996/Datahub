{{ config(materialized='view') }}
-- stg2 for SAT_LNK_CLAIM_PARTY_ROLE (Opus Partner): single source (CLM_INTERESTED_PARTIES), multi-active, so no stitch.
-- Old stg2_clmparty_clm_interested_parties. CLAIM_PARTY_HKEY uses the V2 link expression
-- (claim_id || '|' || part_id, see stg2_op_lnk__clm_interested_parties__claim_party) so it matches LNK_CLAIM_PARTY.
-- The old Opus sat hashed part_id || '|' || claim_id, so this key value differs from the old table.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__clm_interested_parties'
hashed_columns:
  CLAIM_PARTY_HKEY: 'CLAIM_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PARTY_ROLE_TYPE'
      - 'ROLE_SEQUENCE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_PARTY_NK: "'LNK_CLAIM_PARTY|' || claim_id || '|' || part_id"
  PARTY_ROLE_TYPE: 'cast(ip_type as varchar)'
  ROLE_SEQUENCE: 'cast(ip_no as varchar)'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!CLM_INTERESTED_PARTIES'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
