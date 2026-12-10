{{ config(materialized='view') }}
-- stg2 for FINTXN_PREMIUM_OT: hashes FINANCIAL_TRANSACTION_HKEY and HASHDIFF on the stitched row (stitch_fintxn_premium_ot).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_fintxn_premium_ot'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BASE_PREMIUM'
      - 'COLLECTION_MODE'
      - 'DISCOUNT_AMOUNT'
      - 'DISCOUNT_PERCENTAGE'
      - 'GROSS_PREMIUM'
      - 'LOADING_AMOUNT'
      - 'NET_PREMIUM'
      - 'SPECIAL_DISCOUNT_AMOUNT'
      - 'SPECIAL_DISCOUNT_PERCENTAGE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
