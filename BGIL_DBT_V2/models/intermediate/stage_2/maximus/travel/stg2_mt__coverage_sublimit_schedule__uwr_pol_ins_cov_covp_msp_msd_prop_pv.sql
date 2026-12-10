{{ config(materialized='view') }}
-- stg2 for SAT_COVERAGE_SUBLIMIT_SCHEDULE (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_coverage_sublimit_schedule; never coalesced. Multi-active key = ACTIVE_SEQUENCE_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_cov_covp_msp_msd_prop_pv'
hashed_columns:
  COVERAGE_HKEY: 'COVERAGE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACTIVE_SEQUENCE_NUMBER'
      - 'ITEM_DESCRIPTION'
      - 'SUB_LIMIT_AMOUNT'
      - 'SUB_LIMIT_ITEM'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  COVERAGE_NK: "'HUB_COVERAGE|' || (nullif(trim(case when nullif(trim(w0_cover_code),'') is not null then 'COV:' || nullif(trim(w0_cover_code), '') end),''))"
  ACTIVE_SEQUENCE_NUMBER: "coalesce(nullif(trim(sublimit_name), ''),'')"
  ITEM_DESCRIPTION: "items_covered"
  SUB_LIMIT_AMOUNT: "sum_insured"
  SUB_LIMIT_ITEM: "sublimit_name"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
