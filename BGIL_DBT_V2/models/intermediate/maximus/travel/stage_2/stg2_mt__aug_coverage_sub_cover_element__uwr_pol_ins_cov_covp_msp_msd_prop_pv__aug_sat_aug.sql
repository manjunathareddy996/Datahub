{{ config(materialized='view') }}
-- stg2 for SAT_AUG_COVERAGE_SUB_COVER_ELEMENT (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_coverage_sub_cover_element; never coalesced. Multi-active key = SUB_COVER_CODE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_ins_cov_covp_msp_msd_prop_pv__aug_sat_aug_coverage_sub_cover_element'
hashed_columns:
  COVERAGE_HKEY: 'COVERAGE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'SUB_COVER_CODE'
      - 'SUB_COVER_APPLICABILITY'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  COVERAGE_NK: "'HUB_COVERAGE|' || (COVERAGE_BK)"
  SUB_COVER_CODE: "SUB_COVER_CODE"
  SUB_COVER_APPLICABILITY: "SUB_COVER_APPLICABILITY"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
