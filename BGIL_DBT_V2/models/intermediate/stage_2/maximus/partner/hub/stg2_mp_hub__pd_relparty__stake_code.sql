{{ config(materialized='view') }}
-- stg2 for HUB_STAKE_CODE: old stg2_mp__stake_code
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_relparty'
hashed_columns:
  STAKE_CODE_HKEY: 'STAKE_CODE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  STAKE_CODE_BK: "stake_code"
  STAKE_CODE_NK: "'HUB_STAKE_CODE|' || (stake_code)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
