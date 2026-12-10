{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_CONTACT_ADDRESS_LINK (Maximus Partner), source : multi-active, so no stitch.
-- Unioned with the other sources in union_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'unpivot_mp__pd_prop_sp_pv__party_contact_address_link'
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
  PARTY_LOCATION_NK: "'LNK_PARTY_LOCATION|' || (parent_bk)"
  ADDRESS_USAGE_TYPE: "ADDRESS_USAGE_TYPE"
  PRIMARY_ADDRESS_INDICATOR: "PRIMARY_ADDRESS_INDICATOR"
  ADDRESSUSAGETYPE: "ADDRESSUSAGETYPE"
  ADDRESS_PROOF_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
