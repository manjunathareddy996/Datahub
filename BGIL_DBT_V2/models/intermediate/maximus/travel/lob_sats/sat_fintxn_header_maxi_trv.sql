{{ config(materialized='incremental') }}
-- AutomateDV sat for FINTXN_HEADER_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__fintxn_header'
src_pk: 'FINANCIAL_TRANSACTION_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ORG_UNIT_CODE'
  - 'SOURCE_REFERENCE_NUMBER'
  - 'SOURCE_REFERENCE_TYPE'
  - 'TRANSACTION_CHANNEL'
  - 'TRANSACTION_DATE'
  - 'TRANSACTION_NUMBER'
  - 'TRANSACTION_TYPE'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
