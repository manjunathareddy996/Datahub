{{ config(materialized='view') }}
-- stg2 for FINTXN_CLAIM_PAYMENT_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes FINANCIAL_TRANSACTION_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CHEQUE_DATE'
      - 'CHEQUE_NUMBER'
      - 'INSTRUMENT_PAYABLE_AT_LOCATION'
      - 'INSTRUMENT_PRINT_LOCATION_CODE'
      - 'NEFT_APPROVAL_REFERENCE'
      - 'PAYMENT_DATE'
      - 'PAYMENT_MODE'
      - 'UTR_NUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(w1_claimpaymentid),'') is not null then 'PAY:' || nullif(trim(w1_claimpaymentid), '') end),'')"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (nullif(trim(case when nullif(trim(w1_claimpaymentid),'') is not null then 'PAY:' || nullif(trim(w1_claimpaymentid), '') end),''))"
  CHEQUE_DATE: "cheque_date::timestamp_ntz"
  CHEQUE_NUMBER: "cheque_number"
  PAYMENT_DATE: "utr_date::timestamp_ntz"
  PAYMENT_MODE: "payment_mode"
  UTR_NUMBER: "utr_no"
  INSTRUMENT_PAYABLE_AT_LOCATION: "payable_at"
  INSTRUMENT_PRINT_LOCATION_CODE: "print_location_code"
  NEFT_APPROVAL_REFERENCE: "neft_approval"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
