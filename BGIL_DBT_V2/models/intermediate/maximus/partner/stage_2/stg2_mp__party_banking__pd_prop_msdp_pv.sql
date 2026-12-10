{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_BANKING (Maximus Partner), source BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_party_banking; never coalesced. Multi-active key = ACCOUNT_NUMBER_MASKED.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_msdp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACCOUNT_NUMBER_MASKED'
      - 'BANK_CODE'
      - 'BANK_NAME'
      - 'IFSC_CODE'
      - 'MICR_CODE'
      - 'ACCOUNT_HOLDER_NAME'
      - 'ACCOUNT_TYPE'
      - 'BRANCH_NAME'
      - 'PENNYDROPVERIFIEDINDICATOR'
      - 'PRIMARYACCOUNTINDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (foreign_key)"
  ACCOUNT_NUMBER_MASKED: "account_number"
  BANK_CODE: "cast(null as varchar)"
  BANK_NAME: "bank_name"
  IFSC_CODE: "ifsc"
  MICR_CODE: "micr"
  ACCOUNT_HOLDER_NAME: "account_holder_name"
  ACCOUNT_TYPE: "account_type"
  BRANCH_NAME: "bank_branch_name"
  PENNYDROPVERIFIEDINDICATOR: "pennydropless_flag"
  PRIMARYACCOUNTINDICATOR: "primary_secondary"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
