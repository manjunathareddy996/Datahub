{{ config(materialized='view') }}
-- stg2 for HUB_QUOTE: old leg stg2_mt_up__uwr_qpd_polp_msp_imsd_inp_pv__sat_quote_rating_input.QUOTE_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_qpd_polp_msp_imsd_inp_pv__sat_quote_rating_input'
hashed_columns:
  QUOTE_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "QUOTE_BK"
  PARENT_NK: "'HUB_QUOTE|' || (QUOTE_BK)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
