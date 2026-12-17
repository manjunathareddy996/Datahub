{{ config(materialized='view') }}
-- stg2 for HUB_FINANCIAL_TRANSACTION: OCP_POLICY_VERSIONS, a leg the mapping missed. Business key = movement_batch_id.
-- A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_op__ocp_policy_versions'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "movement_batch_id"
  PARENT_NK: "'HUB_FINANCIAL_TRANSACTION|' || (movement_batch_id)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
