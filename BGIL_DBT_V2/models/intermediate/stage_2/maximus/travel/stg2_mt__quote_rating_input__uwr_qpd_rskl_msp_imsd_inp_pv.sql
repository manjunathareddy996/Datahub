{{ config(materialized='view') }}
-- stg2 for SAT_QUOTE_RATING_INPUT (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_quote_rating_input; never coalesced. Multi-active key = FACTOR_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'FACTOR_CODE'
      - 'FACTOR_VALUE'
      - 'PREMIUM_IMPACT'
      - 'RELATIVITY_APPLIED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  FACTOR_CODE: "coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ONE_WAY_PREMIUM'), '#ONE_WAY_PREMIUM'),'')"
  FACTOR_VALUE: "coalesce(premium_rate, rate_per_trip_per_mille, rate_per_trip_per_mille_for_main_sub_cover, office_premium_per_mille_pa, office_premium_per_mille_per_trip, slab_, ace_premium_type)"
  PREMIUM_IMPACT: "coalesce(one_way_premium, round_trip_premium, fixed_one_way_premium, fixed_round_trip_premium, loading_ace, loading_ace_for_main_sub_cover)"
  RELATIVITY_APPLIED: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
