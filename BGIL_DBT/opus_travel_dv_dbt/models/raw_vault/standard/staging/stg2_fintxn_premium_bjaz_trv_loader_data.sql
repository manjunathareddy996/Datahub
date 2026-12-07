{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns SPECIAL_DISCOUNT_AMOUNT (was stg2_aug_fintxn_premium_bjaz_trv_loader_data_spdiscount).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_FINTXN_PREMIUM, table 'BJAZ_TRV_LOADER_DATA'.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_loader_data'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DISCOUNT_AMOUNT'
      - 'LOADING_AMOUNT'
      - 'COLLECTION_MODE'
      - 'BASE_PREMIUM'
      - 'GROSS_PREMIUM'
      - 'SPECIAL_DISCOUNT_AMOUNT'
derived_columns:
  PARENT_BK: 'transactionid'
  PARENT_NK: "'HUB_FINANCIAL_TRANSACTION|' || (transactionid)"
  DISCOUNT_AMOUNT: 'discount'
  LOADING_AMOUNT: 'loading'
  COLLECTION_MODE: 'paymentmode'
  BASE_PREMIUM: 'policy_premium'
  GROSS_PREMIUM: 'totalpremium'
  SPECIAL_DISCOUNT_AMOUNT: 'spdiscount'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_LOADER_DATA'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
