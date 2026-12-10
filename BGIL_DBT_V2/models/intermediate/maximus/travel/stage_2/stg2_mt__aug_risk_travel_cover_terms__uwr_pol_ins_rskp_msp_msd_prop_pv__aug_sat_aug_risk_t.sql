{{ config(materialized='view') }}
-- stg2 for SAT_AUG_RISK_TRAVEL_COVER_TERMS (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_risk_travel_cover_terms; never coalesced. Multi-active key = SUB_COVER_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_ins_rskp_msp_msd_prop_pv__aug_sat_aug_risk_travel_cover_terms'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'SUB_COVER_CODE'
      - 'ACE_COVER_DURATION'
      - 'ACE_SUM_INSURED'
      - 'SUB_COVER_SUM_INSURED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (RISK_OBJECT_BK)"
  SUB_COVER_CODE: "SUB_COVER_CODE"
  ACE_COVER_DURATION: "ACE_COVER_DURATION"
  ACE_SUM_INSURED: "ACE_SUM_INSURED"
  SUB_COVER_SUM_INSURED: "SUB_COVER_SUM_INSURED"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
