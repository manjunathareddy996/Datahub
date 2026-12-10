{{ config(materialized='view') }}
-- stg2 for FIN_RECEIPT_MT: hashes FINANCIAL_TRANSACTION_HKEY and HASHDIFF on the stitched row (stitch_fin_receipt_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_fin_receipt_mt'
hashed_columns:
  FINANCIAL_TRANSACTION_HKEY: 'FINANCIAL_TRANSACTION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AMOUNT_RECEIVED'
      - 'PAYMENT_GATEWAY_REFERENCE'
      - 'REALISATION_DATE'
      - 'RECEIPT_DATE'
      - 'RECEIPT_NUMBER'
      - 'RECEIPT_TYPE'
      - 'COLLECTION_DATE'
      - 'PORTAL_PAYMENT_MODE_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  FINANCIAL_TRANSACTION_NK: "'HUB_FINANCIAL_TRANSACTION|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
