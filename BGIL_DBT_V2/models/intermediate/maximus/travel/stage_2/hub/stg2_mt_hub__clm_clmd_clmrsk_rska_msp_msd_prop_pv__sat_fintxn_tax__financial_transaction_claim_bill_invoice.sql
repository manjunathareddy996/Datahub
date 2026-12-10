{{ config(materialized='view') }}
-- stg2 for HUB_FINANCIAL_TRANSACTION: old leg stg2_mt_up__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax.FINANCIAL_TRANSACTION_HKEY__CLAIM_BILL_INVOICE
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "FINANCIAL_TRANSACTION_BK__CLAIM_BILL_INVOICE"
  PARENT_NK: "'HUB_FINANCIAL_TRANSACTION|' || (FINANCIAL_TRANSACTION_BK__CLAIM_BILL_INVOICE)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
