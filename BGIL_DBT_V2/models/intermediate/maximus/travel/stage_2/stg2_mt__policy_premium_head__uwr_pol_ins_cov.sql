{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_PREMIUM_HEAD (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_premium_head; never coalesced. Multi-active key = ADJUSTED_INDICATOR, COVERAGE_REFERENCE, PREMIUM_HEAD_CODE, SECTION.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_cov'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADJUSTED_INDICATOR'
      - 'COVERAGE_REFERENCE'
      - 'PREMIUM_HEAD_CODE'
      - 'SECTION'
      - 'BASE_AMOUNT'
      - 'LOADING_AMOUNT'
      - 'NET_HEAD_PREMIUM'
      - 'PREMIUM_BASIS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  ADJUSTED_INDICATOR: "'N'"
  COVERAGE_REFERENCE: "nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(cover_code), ''), '')), '#')"
  PREMIUM_HEAD_CODE: "'COVER_NET_PREMIUM'"
  SECTION: "'COVER'"
  BASE_AMOUNT: "cast(null as varchar)"
  LOADING_AMOUNT: "cast(null as varchar)"
  NET_HEAD_PREMIUM: "net_premium"
  PREMIUM_BASIS: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
