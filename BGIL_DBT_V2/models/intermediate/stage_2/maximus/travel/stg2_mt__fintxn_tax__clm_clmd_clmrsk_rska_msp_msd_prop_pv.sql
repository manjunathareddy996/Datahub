{{ config(materialized='view') }}
-- stg2 for SAT_FINTXN_TAX (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_fintxn_tax; never coalesced. Multi-active key = TAX_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'TAX_TYPE'
      - 'CESS_AMOUNT'
      - 'SERVICE_TAX_AMOUNT'
      - 'CGST_AMOUNT'
      - 'CGST_RATE'
      - 'IGST_AMOUNT'
      - 'IGST_RATE'
      - 'PLACE_OF_SUPPLY'
      - 'SGST_AMOUNT'
      - 'SGST_RATE'
      - 'TAX_APPLICABLE_INDICATOR'
      - 'TAX_INVOICE_DATE'
      - 'TAX_INVOICE_NUMBER'
      - 'TAX_RATE'
      - 'TDS_AMOUNT'
      - 'TDS_RATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (FINANCIAL_TRANSACTION_BK__CLAIM_BILL_INVOICE)"
  TAX_TYPE: "TAX_TYPE"
  CESS_AMOUNT: "cast(null as varchar)"
  SERVICE_TAX_AMOUNT: "cast(null as varchar)"
  CGST_AMOUNT: "CGST_AMOUNT"
  CGST_RATE: "CGST_RATE"
  IGST_AMOUNT: "IGST_AMOUNT"
  IGST_RATE: "IGST_RATE"
  PLACE_OF_SUPPLY: "PLACE_OF_SUPPLY"
  SGST_AMOUNT: "SGST_AMOUNT"
  SGST_RATE: "SGST_RATE"
  TAX_APPLICABLE_INDICATOR: "TAX_APPLICABLE_INDICATOR"
  TAX_INVOICE_DATE: "TAX_INVOICE_DATE::timestamp_ntz"
  TAX_INVOICE_NUMBER: "TAX_INVOICE_NUMBER"
  TAX_RATE: "TAX_RATE"
  TDS_AMOUNT: "TDS_AMOUNT"
  TDS_RATE: "TDS_RATE"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
