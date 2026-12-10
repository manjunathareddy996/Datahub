{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_SUM_INSURED_BREAKUP (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_sum_insured_breakup; never coalesced. Multi-active key = SUM_INSURED_HEAD.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_rskp_sp_pv'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'SUM_INSURED_HEAD'
      - 'SUM_INSURED_AMOUNT'
      - 'SUM_INSURED_BREAK_UP_DETAIL'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  SUM_INSURED_HEAD: "nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(cover_code), '') || '#COVER_SI_TXN_CCY'"
  SUM_INSURED_AMOUNT: "cover_sum_insured_in_transaction_currency"
  SUM_INSURED_BREAK_UP_DETAIL: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
