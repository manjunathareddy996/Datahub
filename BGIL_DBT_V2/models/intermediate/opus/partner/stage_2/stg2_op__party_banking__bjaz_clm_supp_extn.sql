{{ config(materialized='view') }}
-- stg2 for SAT_PARTY_BANKING (Opus Partner), source BJAZ_CLM_SUPP_EXTN: multi-active, so no stitch.
-- Unioned with the other sources in union_party_banking; never coalesced. Multi-active key = ACCOUNT_NUMBER_MASKED.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_clm_supp_extn'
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
  PARTY_NK: "'HUB_PARTY|' || (partner_id)"
  ACCOUNT_NUMBER_MASKED: "supp_bank_acc_no"
  BANK_CODE: "cast(null as varchar)"
  BANK_NAME: "supp_bank_name"
  IFSC_CODE: "cast(null as varchar)"
  MICR_CODE: "cast(null as varchar)"
  ACCOUNT_HOLDER_NAME: "cast(null as varchar)"
  ACCOUNT_TYPE: "cast(null as varchar)"
  BRANCH_NAME: "cast(null as varchar)"
  PENNYDROPVERIFIEDINDICATOR: "cast(null as varchar)"
  PRIMARYACCOUNTINDICATOR: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_CLM_SUPP_EXTN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
