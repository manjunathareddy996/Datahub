{{ config(materialized='view') }}
-- stg2 for HUB_POLICY: old leg stg2_hub_bjaz_t_kyc_poa_document__policy
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_t_kyc_poa_document'
hashed_columns:
  POLICY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "upper(case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end)"
  PARENT_NK: "'HUB_POLICY|' || (upper(case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end))"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
