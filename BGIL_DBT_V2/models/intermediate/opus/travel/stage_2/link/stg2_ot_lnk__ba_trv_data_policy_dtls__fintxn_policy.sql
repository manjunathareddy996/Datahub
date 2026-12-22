{{ config(materialized='view') }}
-- stg2 for LNK_FINTXN_POLICY: old stg2_lnk_fintxn_policy (opus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg keyed on the policy number, the same key HUB_POLICY is built on (POLICY_REF column of this table); it was trv_data_no.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  POLICY_HKEY: 'POLICY_NK'
  FINTXN_POLICY_HKEY: 'FINTXN_POLICY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || ((transaction_id))"
  POLICY_NK: "'HUB_POLICY|' || ((policy_ref))"
  FINTXN_POLICY_NK: "'LNK_FINTXN_POLICY|' || ((transaction_id)) || '|' || ((policy_ref))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
