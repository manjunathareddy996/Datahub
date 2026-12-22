{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_CHANNEL: old stg2_lnk_policy_channel (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg keyed on the policy number, the same key HUB_POLICY is built on (POLICY_REF column of this table); it was trv_data_no.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  POLICY_CHANNEL_HKEY: 'POLICY_CHANNEL_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || ((policy_ref))"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || ((intermediary_code))"
  POLICY_CHANNEL_NK: "'LNK_POLICY_CHANNEL|' || ((policy_ref)) || '|' || ((intermediary_code))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
