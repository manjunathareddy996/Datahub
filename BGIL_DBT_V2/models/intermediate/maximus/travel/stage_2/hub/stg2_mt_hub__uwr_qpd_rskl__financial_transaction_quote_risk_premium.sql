{{ config(materialized='view') }}
-- stg2 for HUB_FINANCIAL_TRANSACTION: old leg stg2_mt__uwr_qpd_rskl.FINANCIAL_TRANSACTION_HKEY__QUOTE_RISK_PREMIUM
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(pol_risk_id),'')) is not null then 'QUOTEPREM:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),'')"
  PARENT_NK: "'HUB_FINANCIAL_TRANSACTION|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(pol_risk_id),'')) is not null then 'QUOTEPREM:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
