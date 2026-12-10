{{ config(materialized='view') }}
-- stg2 for LNK_AGREEMENT_CHANNEL: old stg2_lnk_agreement_channel (opus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  AGREEMENT_HKEY: 'AGREEMENT_NK'
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  AGREEMENT_CHANNEL_HKEY: 'AGREEMENT_CHANNEL_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  AGREEMENT_NK: "'HUB_AGREEMENT|' || ((cft_mst_contract_id))"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || ((intermediary_code))"
  AGREEMENT_CHANNEL_NK: "'LNK_AGREEMENT_CHANNEL|' || ((cft_mst_contract_id)) || '|' || ((intermediary_code))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
