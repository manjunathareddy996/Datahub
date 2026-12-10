{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_RESERVE (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_reserve; never coalesced. Multi-active key = RESERVE_HEAD.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmpay_payp_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'RESERVE_HEAD'
      - 'CURRENT_RESERVE_AMOUNT'
      - 'INITIAL_RESERVE_AMOUNT'
      - 'OUTSTANDING_RESERVE_AMOUNT'
      - 'PAID_TO_DATE_AMOUNT'
      - 'RESERVE_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  RESERVE_HEAD: "coalesce(nullif(trim(w2_payreservetypre), ''),'')"
  CURRENT_RESERVE_AMOUNT: "final_reserve"
  INITIAL_RESERVE_AMOUNT: "initial_reserve"
  OUTSTANDING_RESERVE_AMOUNT: "cast(null as varchar)"
  PAID_TO_DATE_AMOUNT: "cast(null as varchar)"
  RESERVE_TYPE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
