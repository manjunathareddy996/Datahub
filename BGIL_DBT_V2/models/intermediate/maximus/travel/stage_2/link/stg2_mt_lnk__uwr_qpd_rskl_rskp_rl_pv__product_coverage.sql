{{ config(materialized='view') }}
-- stg2 for LNK_PRODUCT_COVERAGE: old stg2_mt_lk__product_coverage (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv'
hashed_columns:
  PRODUCT_HKEY: 'PRODUCT_NK'
  COVERAGE_HKEY: 'COVERAGE_NK'
  PRODUCT_COVERAGE_HKEY: 'PRODUCT_COVERAGE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PRODUCT_NK: "'HUB_PRODUCT|' || (nullif(trim(case when nullif(trim(w3_product_code),'') is not null then 'PROD:' || nullif(trim(w3_product_code), '') end),''))"
  COVERAGE_NK: "'HUB_COVERAGE|' || (nullif(trim(case when nullif(trim(cover_code),'') is not null then 'COV:' || nullif(trim(cover_code), '') end),''))"
  PRODUCT_COVERAGE_NK: "'LNK_PRODUCT_COVERAGE|' || ((nullif(trim(case when nullif(trim(w3_product_code),'') is not null then 'PROD:' || nullif(trim(w3_product_code), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(cover_code),'') is not null then 'COV:' || nullif(trim(cover_code), '') end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
