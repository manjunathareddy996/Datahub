{{ config(materialized='view') }}
-- stg2 for LNK_FINTXN_INSTRUMENT: old stg2_mt_lk__fintxn_instrument (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_pol_policy_payment_information'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  PAYMENT_INSTRUMENT_HKEY: 'PAYMENT_INSTRUMENT_NK'
  FINTXN_INSTRUMENT_HKEY: 'FINTXN_INSTRUMENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (nullif(trim(case when nullif(trim(transaction_id),'') is not null then nullif(trim(transaction_id), '') end),''))"
  PAYMENT_INSTRUMENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || (nullif(trim(case when nullif(trim(cheque_number),'') is not null then 'CHEQUE:' || nullif(trim(cheque_number), '') end),''))"
  FINTXN_INSTRUMENT_NK: "'LNK_FINTXN_INSTRUMENT|' || ((nullif(trim(case when nullif(trim(transaction_id),'') is not null then nullif(trim(transaction_id), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(cheque_number),'') is not null then 'CHEQUE:' || nullif(trim(cheque_number), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
