{{ config(materialized='incremental') }}

-- TRAVEL STANDARD-MODEL sat() for SAT_FINTXN_PREMIUM (parent HUB_FINANCIAL_TRANSACTION).
-- Round-2: added BJAZ_TRV_LOADER_LOG_TABLE via the new degenerate transaction key.
-- data_7 sync (MAPPER_NOTE_TRAVEL_DATA7_SYNC.md): DISCOUNT_PERCENTAGE folded in from
-- SAT_AUG_FINTXN_PREMIUM -- see stg2_fintxn_premium_ba_trv_data_policy_dtls.sql's
-- header. Only that one branch populates it; AutomateDV nulls it for the other two
-- source_model entries automatically.

-- MERGED: includes the former SAT_AUG_FINTXN_PREMIUM columns (SPECIAL_DISCOUNT_AMOUNT, SPECIAL_DISCOUNT_PERCENTAGE).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_fintxn_premium_ba_trv_data_policy_dtls'
  - 'stg2_fintxn_premium_bjaz_trv_loader_data'
  - 'stg2_fintxn_premium_bjaz_trv_loader_log_table'
src_pk: 'FINANCIAL_TRANSACTION_HKEY'
src_payload:
  - 'BASE_PREMIUM'
  - 'COLLECTION_MODE'
  - 'DISCOUNT_AMOUNT'
  - 'DISCOUNT_PERCENTAGE'
  - 'GROSS_PREMIUM'
  - 'LOADING_AMOUNT'
  - 'NET_PREMIUM'
  - 'SPECIAL_DISCOUNT_AMOUNT'
  - 'SPECIAL_DISCOUNT_PERCENTAGE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_fintxn_premium_ba_trv_data_policy_dtls: 'OPUS_TRAVEL'
  stg2_fintxn_premium_bjaz_trv_loader_data: 'OPUS_TRAVEL'
  stg2_fintxn_premium_bjaz_trv_loader_log_table: 'OPUS_TRAVEL'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map']) }}
