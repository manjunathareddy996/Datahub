{{ config(materialized='view') }}
-- stg2 for SAT_FIN_CHARGE_RATE (Opus Travel), source BA_TRV_DATA_POLICY_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_fin_charge_rate; never coalesced. Multi-active key = CHARGE_TYPE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_ot__ba_trv_data_policy_dtls'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CHARGE_TYPE_CK'
      - 'ADDITIONAL_LOADING_RATE'
      - 'CHARGE_AMOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || (transaction_id)"
  CHARGE_TYPE_CK: "'Additional Loading'"
  ADDITIONAL_LOADING_RATE: "loading_per"
  CHARGE_AMOUNT: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BA_TRV_DATA_POLICY_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
