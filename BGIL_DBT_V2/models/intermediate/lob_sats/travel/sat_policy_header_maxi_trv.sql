{{ config(materialized='incremental') }}
-- AutomateDV sat for POLICY_HEADER_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__policy_header'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CO_INSURANCE_INDICATOR'
  - 'CURRENCY_CODE'
  - 'FIRST_YEAR_INDICATOR'
  - 'POLICYHOLDER_REFERENCE'
  - 'POLICY_CHANNEL_TYPE'
  - 'POLICY_REFERENCE_NUMBER'
  - 'POLICY_REMARKS'
  - 'POLICY_STATUS'
  - 'POLICY_SUB_STATUS'
  - 'POLICY_TERM'
  - 'POLICY_TYPE'
  - 'PREMIUM_FREQUENCY'
  - 'PREMIUM_PAYER_REFERENCE'
  - 'PRODUCT_REFERENCE'
  - 'RISK_END_TIME'
  - 'RISK_EXPIRY_DATE'
  - 'RISK_INCEPTION_DATE'
  - 'RISK_START_TIME'
  - 'SUM_INSURED_TOTAL'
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
