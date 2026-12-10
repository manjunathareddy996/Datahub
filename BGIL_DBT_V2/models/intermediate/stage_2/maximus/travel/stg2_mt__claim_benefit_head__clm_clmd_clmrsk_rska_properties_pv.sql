{{ config(materialized='view') }}
-- stg2 for SAT_CLAIM_BENEFIT_HEAD (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_claim_benefit_head; never coalesced. Multi-active key = BENEFIT_HEAD_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BENEFIT_HEAD_CODE'
      - 'APPROVED_AMOUNT'
      - 'CLAIMED_AMOUNT'
      - 'DEDUCTION_AMOUNT'
      - 'DEDUCTION_REASON'
      - 'HEAD_DESCRIPTION'
      - 'SUB_LIMIT_APPLIED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  BENEFIT_HEAD_CODE: "nullif(trim(coalesce(nullif(trim(cover_code), ''), '') || '#' || coalesce(nullif(trim(subcover_code), ''), '')), '#')"
  APPROVED_AMOUNT: "cast(null as varchar)"
  CLAIMED_AMOUNT: "cast(null as varchar)"
  DEDUCTION_AMOUNT: "difference_in_amount"
  DEDUCTION_REASON: "cast(null as varchar)"
  HEAD_DESCRIPTION: "subcover_name"
  SUB_LIMIT_APPLIED: "sublimit"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
