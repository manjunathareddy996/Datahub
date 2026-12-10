{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_BANKING (Maximus Partner), source BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_party_banking; never coalesced. Multi-active key = ACCOUNT_NUMBER_MASKED.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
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
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  ACCOUNT_NUMBER_MASKED: "coalesce(account_no, owner_acct)"
  BANK_CODE: "cast(null as varchar)"
  BANK_NAME: "cast(null as varchar)"
  IFSC_CODE: "cast(null as varchar)"
  MICR_CODE: "cast(null as varchar)"
  ACCOUNT_HOLDER_NAME: "cast(null as varchar)"
  ACCOUNT_TYPE: "account_category_code"
  BRANCH_NAME: "cast(null as varchar)"
  PENNYDROPVERIFIEDINDICATOR: "cast(null as varchar)"
  PRIMARYACCOUNTINDICATOR: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
