{{ config(materialized='view') }}
-- stg2 for SAT_QUOTE_RATING_INPUT (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_quote_rating_input; never coalesced. Multi-active key = FACTOR_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv'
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
  FACTOR_CODE: "nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '') || '#' || 'BASE_AMT_ON_CURRENT_PMM_SLAB'), '##BASE_AMT_ON_CURRENT_PMM_SLAB')"
  FACTOR_VALUE: "coalesce(base_amt_on_current_pmm_slab, office_premium_per_mile, office_premium_per_mileloading, office_premium_per_mille_accident_only, office_premium_per_mille_emergency_opd_expenses_for_sickness, office_premium_per_mille_pa, office_premium_per_mille_pa_accident_only, office_premium_per_mille_pa_air_ambulance, office_premium_per_mille_pa_death, office_premium_per_mille_pa_for_sickness_only, office_premium_per_mille_pa_fracture_care_benefit, office_premium_per_mille_pa_ppd, office_premium_per_mille_pa_ptd, office_premium_per_mille_pa_repatriation_of_mortal_remains, office_premium_per_mille_pa_replacement_and_rearrangement_of_staff, office_premium_per_mille_pa_road, office_premium_per_mille_per_trip, pmm_adj_factor_for_prd_elapsed, pmm_adj_factor_for_prd_remain, pmm_adj_factor_for_product_remain, relativityace, risk_factorace, risk_load_factorace, short_term_factorace, rate, rateace_domestic, rate_for_daily_allowance_pa, premium_per_day, rate_basisace_domestic, slab_details)"
  PREMIUM_IMPACT: "cast(null as varchar)"
  RELATIVITY_APPLIED: "common_carrier_relativity"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
