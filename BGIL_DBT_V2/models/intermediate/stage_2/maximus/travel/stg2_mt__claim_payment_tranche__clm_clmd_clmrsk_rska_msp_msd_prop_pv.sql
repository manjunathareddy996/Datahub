{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_PAYMENT_TRANCHE (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_payment_tranche; never coalesced. Multi-active key = TRANCHE_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'TRANCHE_NUMBER'
      - 'APPROVAL_REFERENCE'
      - 'FINAL_INDICATOR'
      - 'GROSS_AMOUNT'
      - 'HOLD_INDICATOR'
      - 'HOLD_REASON'
      - 'NET_AMOUNT'
      - 'PAYMENT_DATE'
      - 'PAYMENT_MODE'
      - 'PAYMENT_TYPE'
      - 'STATUS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  TRANCHE_NUMBER: "coalesce(nullif(trim(payment_id), ''),'')"
  APPROVAL_REFERENCE: "cast(null as varchar)"
  FINAL_INDICATOR: "payment_type_interimfinal"
  GROSS_AMOUNT: "cast(null as varchar)"
  HOLD_INDICATOR: "no_payment_release_flag"
  HOLD_REASON: "no_payment_release_reason"
  NET_AMOUNT: "cast(null as varchar)"
  PAYMENT_DATE: "payment_date::timestamp_ntz"
  PAYMENT_MODE: "payment_mode"
  PAYMENT_TYPE: "type_of_payment"
  STATUS: "payment_status"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
