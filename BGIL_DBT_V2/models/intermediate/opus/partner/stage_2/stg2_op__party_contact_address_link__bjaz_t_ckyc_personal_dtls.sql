{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_CONTACT_ADDRESS_LINK (Opus Partner), source BJAZ_T_CKYC_PERSONAL_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_t_ckyc_personal_dtls'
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
  PARTY_LOCATION_NK: "'LNK_PARTY_LOCATION|' || (nullif('CKYC:' || upper(trim(coalesce(ckyc_no,''))), 'CKYC:') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_country))), ''), ''))"
  ADDRESS_USAGE_TYPE: "'CORRESPONDENCE'"
  PRIMARY_ADDRESS_INDICATOR: "cast(null as varchar)"
  ADDRESSUSAGETYPE: "cast(null as varchar)"
  ADDRESS_PROOF_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_T_CKYC_PERSONAL_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
