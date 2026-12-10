{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_CONTACT_ADDRESS_LINK (Opus Partner), source BJAZ_CP_ADDRESS_LINK: multi-active, so no stitch.
-- Unioned with the other sources in union_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_cp_address_link'
hashed_columns:
  PARTY_LOCATION_HKEY: 'PARTY_LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_USAGE_TYPE'
      - 'PRIMARY_ADDRESS_INDICATOR'
      - 'ADDRESSUSAGETYPE'
      - 'ADDRESS_PROOF_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_LOCATION_NK: "'LNK_PARTY_LOCATION|' || (part_id || '|' || add_id)"
  ADDRESS_USAGE_TYPE: "to_varchar(add_type)"
  PRIMARY_ADDRESS_INDICATOR: "primary_yn"
  ADDRESSUSAGETYPE: "cast(null as varchar)"
  ADDRESS_PROOF_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_CP_ADDRESS_LINK'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
