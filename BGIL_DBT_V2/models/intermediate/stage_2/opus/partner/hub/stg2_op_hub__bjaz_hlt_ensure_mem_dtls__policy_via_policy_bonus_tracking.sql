{{ config(materialized='view') }}
-- stg2 for HUB_POLICY: old stg2_policy_bonus_tracking via stitch_policy_bonus_tracking source OPUS_PARTNER_BJAZ_HLT_ENSURE_MEM_DTLS
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_hlt_ensure_mem_dtls'
hashed_columns:
  POLICY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "contract_id"
  PARENT_NK: "'HUB_POLICY|' || (contract_id)"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
