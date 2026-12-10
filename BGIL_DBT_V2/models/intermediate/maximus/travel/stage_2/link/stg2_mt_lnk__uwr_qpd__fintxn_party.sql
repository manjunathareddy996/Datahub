{{ config(materialized='view') }}
-- stg2 for LNK_FINTXN_PARTY: old stg2_mt_lk__fintxn_party (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_qpd'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  PARTY_HKEY: 'PARTY_NK'
  FINTXN_PARTY_HKEY: 'FINTXN_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (nullif(trim(case when nullif(trim(policy_quote_number),'') is not null then 'QUOTEPREM:' || nullif(trim(policy_quote_number), '') end),''))"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(policy_holder_code),'') is not null then nullif(trim(policy_holder_code), '') end),''))"
  FINTXN_PARTY_NK: "'LNK_FINTXN_PARTY|' || ((nullif(trim(case when nullif(trim(policy_quote_number),'') is not null then 'QUOTEPREM:' || nullif(trim(policy_quote_number), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(policy_holder_code),'') is not null then nullif(trim(policy_holder_code), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
