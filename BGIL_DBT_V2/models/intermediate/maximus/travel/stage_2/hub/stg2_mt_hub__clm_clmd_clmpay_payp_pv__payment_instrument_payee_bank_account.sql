{{ config(materialized='view') }}
-- stg2 for HUB_PAYMENT_INSTRUMENT: old leg stg2_mt__clm_clmd_clmpay_payp_pv.PAYMENT_INSTRUMENT_HKEY__PAYEE_BANK_ACCOUNT
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
hashed_columns:
  PAYMENT_INSTRUMENT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(account_number),'') is not null then 'ACCT:' || nullif(trim(account_number), '') end),'')"
  PARENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || (nullif(trim(case when nullif(trim(account_number),'') is not null then 'ACCT:' || nullif(trim(account_number), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
