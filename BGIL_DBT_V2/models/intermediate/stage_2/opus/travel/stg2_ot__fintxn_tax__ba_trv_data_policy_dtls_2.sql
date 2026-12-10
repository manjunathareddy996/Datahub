{{ config(materialized='view') }}
-- stg2 for SAT_FINTXN_TAX (Opus Travel), source BA_TRV_DATA_POLICY_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_fintxn_tax; never coalesced. Multi-active key = TAX_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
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
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (transaction_id)"
  TAX_TYPE: "'service_tax'"
  CESS_AMOUNT: "cast(null as varchar)"
  SERVICE_TAX_AMOUNT: "service_tax_amt"
  CGST_AMOUNT: "cast(null as varchar)"
  CGST_RATE: "cast(null as varchar)"
  IGST_AMOUNT: "cast(null as varchar)"
  IGST_RATE: "cast(null as varchar)"
  PLACE_OF_SUPPLY: "cast(null as varchar)"
  SGST_AMOUNT: "cast(null as varchar)"
  SGST_RATE: "cast(null as varchar)"
  TAX_APPLICABLE_INDICATOR: "cast(null as varchar)"
  TAX_INVOICE_DATE: "cast(null as varchar)"
  TAX_INVOICE_NUMBER: "cast(null as varchar)"
  TAX_RATE: "cast(null as varchar)"
  TDS_AMOUNT: "cast(null as varchar)"
  TDS_RATE: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BA_TRV_DATA_POLICY_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
