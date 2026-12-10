{{ config(materialized='view') }}
-- stg2 for HUB_PARTY: old leg stg2_mp__pd_party_addr_prop_pv.PARTY_BK
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_party_addr_prop_pv'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "foreign_key"
  PARENT_NK: "'HUB_PARTY|' || (foreign_key)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
