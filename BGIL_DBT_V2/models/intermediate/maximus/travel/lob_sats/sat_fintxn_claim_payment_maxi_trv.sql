{{ config(materialized='incremental') }}
-- AutomateDV sat for FINTXN_CLAIM_PAYMENT_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__fintxn_claim_payment'
src_pk: 'FINANCIAL_TRANSACTION_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CHEQUE_DATE'
  - 'CHEQUE_NUMBER'
  - 'INSTRUMENT_PAYABLE_AT_LOCATION'
  - 'INSTRUMENT_PRINT_LOCATION_CODE'
  - 'NEFT_APPROVAL_REFERENCE'
  - 'PAYMENT_DATE'
  - 'PAYMENT_MODE'
  - 'UTR_NUMBER'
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
