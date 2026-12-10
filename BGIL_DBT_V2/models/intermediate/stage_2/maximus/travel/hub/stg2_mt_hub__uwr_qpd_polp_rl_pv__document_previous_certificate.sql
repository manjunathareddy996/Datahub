{{ config(materialized='view') }}
-- stg2 for HUB_DOCUMENT: old leg stg2_mt__uwr_qpd_polp_rl_pv.DOCUMENT_HKEY__PREVIOUS_CERTIFICATE
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_polp_rl_pv'
hashed_columns:
  DOCUMENT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(old_coi_number),'') is not null then 'COI:' || nullif(trim(old_coi_number), '') end),'')"
  PARENT_NK: "'HUB_DOCUMENT|' || (nullif(trim(case when nullif(trim(old_coi_number),'') is not null then 'COI:' || nullif(trim(old_coi_number), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
