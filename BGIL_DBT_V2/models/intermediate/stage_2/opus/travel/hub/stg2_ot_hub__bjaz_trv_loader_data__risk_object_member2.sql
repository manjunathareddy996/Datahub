{{ config(materialized='view') }}
-- stg2 for HUB_RISK_OBJECT: old leg stg2_hub_bjaz_trv_loader_data__risk_object_member2
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_data'
hashed_columns:
  RISK_OBJECT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "policy_ref || '|MEMBER2'"
  PARENT_NK: "'HUB_RISK_OBJECT|' || (policy_ref || '|MEMBER2')"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
