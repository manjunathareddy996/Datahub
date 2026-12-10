{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_KYC_REFERENCE (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_party_kyc_reference; never coalesced. Multi-active key = KYC_REFERENCE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_ins_mbr_pp_sp_pv__sat_party_kyc_reference'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'KYC_REFERENCE_TYPE'
      - 'VERIFICATION_STATUS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (PARTY_BK__INSURED_MEMBER)"
  KYC_REFERENCE_TYPE: "KYC_REFERENCE_TYPE"
  VERIFICATION_STATUS: "VERIFICATION_STATUS"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
