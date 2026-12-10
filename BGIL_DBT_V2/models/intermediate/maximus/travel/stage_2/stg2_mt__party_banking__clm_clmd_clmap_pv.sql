{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_BANKING (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_party_banking; never coalesced. Multi-active key = ACCOUNT_NUMBER_MASKED.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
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
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),''))"
  ACCOUNT_NUMBER_MASKED: "coalesce(nullif(trim(bank_account_number), ''),'')"
  BANK_CODE: "cast(null as varchar)"
  BANK_NAME: "bank_name"
  IFSC_CODE: "coalesce(bank_ifsc_code, ifsc)"
  MICR_CODE: "micr_code"
  ACCOUNT_HOLDER_NAME: "name_on_bank_ac"
  ACCOUNT_TYPE: "coalesce(account_type, bank_account_type)"
  BRANCH_NAME: "bank_branch"
  PENNYDROPVERIFIEDINDICATOR: "cast(null as varchar)"
  PRIMARYACCOUNTINDICATOR: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
