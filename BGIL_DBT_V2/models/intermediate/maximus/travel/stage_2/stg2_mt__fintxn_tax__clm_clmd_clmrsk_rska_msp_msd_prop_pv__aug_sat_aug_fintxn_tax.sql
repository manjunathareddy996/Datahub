{{ config(materialized='view') }}
-- stg2 for SAT_FINTXN_TAX (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_fintxn_tax; never coalesced. Multi-active key = TAX_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__aug_sat_aug_fintxn_tax'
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
      - 'INVOICE_MODE'
      - 'SUPPLIER_INVOICE_NUMBER'
      - 'TDS_CERTIFICATE_NUMBER'
      - 'TDS_DEMAND_DRAFT_PAYABLE_AT'
      - 'TDS_DEMAND_DRAFT_STATE'
      - 'TDS_NON_DEDUCTION_INDICATOR'
      - 'TDS_NON_DEDUCTION_REASON'
      - 'TDS_REMITTANCE_MODE'
      - 'TDS_REMITTANCE_PORTAL_REFERENCE_NUMBER'
      - 'TDS_SEPARATE_CHEQUE_INDICATOR'
      - 'TDS_SEPARATE_PAYMENT_INDICATOR'
      - 'TDS_SOURCE_SYSTEM_REFERENCE_NUMBER'
      - 'TDS_WAIVED_INDICATOR'
      - 'TDS_WAIVED_REASON'
      - 'UGST_AMOUNT'
      - 'UGST_RATE'
      - 'UTGST_AMOUNT'
      - 'VAT_REGISTRATION_NUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (FINANCIAL_TRANSACTION_BK__CLAIM_PAYMENT)"
  TAX_TYPE: "TAX_TYPE"
  CESS_AMOUNT: "cast(null as varchar)"
  SERVICE_TAX_AMOUNT: "cast(null as varchar)"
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
  INVOICE_MODE: "INVOICE_MODE"
  SUPPLIER_INVOICE_NUMBER: "SUPPLIER_INVOICE_NUMBER"
  TDS_CERTIFICATE_NUMBER: "TDS_CERTIFICATE_NUMBER"
  TDS_DEMAND_DRAFT_PAYABLE_AT: "TDS_DEMAND_DRAFT_PAYABLE_AT"
  TDS_DEMAND_DRAFT_STATE: "TDS_DEMAND_DRAFT_STATE"
  TDS_NON_DEDUCTION_INDICATOR: "TDS_NON_DEDUCTION_INDICATOR"
  TDS_NON_DEDUCTION_REASON: "TDS_NON_DEDUCTION_REASON"
  TDS_REMITTANCE_MODE: "TDS_REMITTANCE_MODE"
  TDS_REMITTANCE_PORTAL_REFERENCE_NUMBER: "TDS_REMITTANCE_PORTAL_REFERENCE_NUMBER"
  TDS_SEPARATE_CHEQUE_INDICATOR: "TDS_SEPARATE_CHEQUE_INDICATOR"
  TDS_SEPARATE_PAYMENT_INDICATOR: "TDS_SEPARATE_PAYMENT_INDICATOR"
  TDS_SOURCE_SYSTEM_REFERENCE_NUMBER: "TDS_SOURCE_SYSTEM_REFERENCE_NUMBER"
  TDS_WAIVED_INDICATOR: "TDS_WAIVED_INDICATOR"
  TDS_WAIVED_REASON: "TDS_WAIVED_REASON"
  UGST_AMOUNT: "UGST_AMOUNT"
  UGST_RATE: "UGST_RATE"
  UTGST_AMOUNT: "UTGST_AMOUNT"
  VAT_REGISTRATION_NUMBER: "VAT_REGISTRATION_NUMBER"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
