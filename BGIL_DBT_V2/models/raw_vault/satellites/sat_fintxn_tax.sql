{{ config(materialized='incremental') }}
-- Merged SAT_FINTXN_TAX: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = TAX_TYPE.
-- Keyed on FINANCIAL_TRANSACTION_SYSTEM_HKEY = hash(FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). FINANCIAL_TRANSACTION_HKEY is kept as an extra column for joins to the parent.
-- Loads union_fintxn_tax (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
{%- set yaml_metadata -%}
source_model: 'union_fintxn_tax'
src_pk: 'FINANCIAL_TRANSACTION_SYSTEM_HKEY'
src_extra_columns:
  - 'FINANCIAL_TRANSACTION_HKEY'
  - 'DBT_RUN_TS'
src_cdk:
  - 'TAX_TYPE'
src_payload:
  - 'CESS_AMOUNT'
  - 'SERVICE_TAX_AMOUNT'
  - 'CGST_AMOUNT'
  - 'CGST_RATE'
  - 'IGST_AMOUNT'
  - 'IGST_RATE'
  - 'PLACE_OF_SUPPLY'
  - 'SGST_AMOUNT'
  - 'SGST_RATE'
  - 'TAX_APPLICABLE_INDICATOR'
  - 'TAX_INVOICE_DATE'
  - 'TAX_INVOICE_NUMBER'
  - 'TAX_RATE'
  - 'TDS_AMOUNT'
  - 'TDS_RATE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_extra_columns=metadata_dict['src_extra_columns'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}
