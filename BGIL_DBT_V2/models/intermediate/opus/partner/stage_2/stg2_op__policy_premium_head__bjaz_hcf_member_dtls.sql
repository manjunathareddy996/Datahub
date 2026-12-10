{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_PREMIUM_HEAD (Opus Partner), source BJAZ_HCF_MEMBER_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_premium_head; never coalesced. Multi-active key = ADJUSTED_INDICATOR, COVERAGE_REFERENCE, PREMIUM_HEAD_CODE, SECTION.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_hcf_member_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADJUSTED_INDICATOR'
      - 'COVERAGE_REFERENCE'
      - 'PREMIUM_HEAD_CODE'
      - 'SECTION'
      - 'BASE_AMOUNT'
      - 'LOADING_AMOUNT'
      - 'NET_HEAD_PREMIUM'
      - 'PREMIUM_BASIS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (contract_id)"
  ADJUSTED_INDICATOR: "cast(null as varchar)"
  COVERAGE_REFERENCE: "cast(null as varchar)"
  PREMIUM_HEAD_CODE: "cast(null as varchar)"
  SECTION: "cast(null as varchar)"
  BASE_AMOUNT: "float_premium"
  LOADING_AMOUNT: "cast(null as varchar)"
  NET_HEAD_PREMIUM: "cast(null as varchar)"
  PREMIUM_BASIS: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_HCF_MEMBER_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
