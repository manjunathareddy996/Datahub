{{ config(materialized='view') }}
-- stg2 for LNK_CLAIM_PAYMENT_INSTRUMENT: old stg2_mt_lk__claim_payment_instrument (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  PAYMENT_INSTRUMENT_HKEY: 'PAYMENT_INSTRUMENT_NK'
  CLAIM_PAYMENT_INSTRUMENT_HKEY: 'CLAIM_PAYMENT_INSTRUMENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  PAYMENT_INSTRUMENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || (nullif(trim(case when nullif(trim(account_number),'') is not null then 'ACCT:' || nullif(trim(account_number), '') end),''))"
  CLAIM_PAYMENT_INSTRUMENT_NK: "'LNK_CLAIM_PAYMENT_INSTRUMENT|' || ((nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))) || '|' || ((nullif(trim(case when nullif(trim(account_number),'') is not null then 'ACCT:' || nullif(trim(account_number), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
