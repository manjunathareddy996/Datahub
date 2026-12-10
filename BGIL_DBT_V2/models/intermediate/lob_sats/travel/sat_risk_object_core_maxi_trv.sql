{{ config(materialized='incremental') }}
-- AutomateDV sat for RISK_OBJECT_CORE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__risk_object_core'
src_pk: 'RISK_OBJECT_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'EXPOSURE_QUANTITY'
  - 'EXPOSURE_UNIT'
  - 'RISK_CLASS_CODE'
  - 'RISK_OBJECT_DESCRIPTION'
  - 'RISK_OBJECT_REFERENCE_NUMBER'
  - 'RISK_OBJECT_TYPE'
  - 'RISK_ENTRY_DATE'
  - 'RISK_LEVEL_EXCHANGE_RATE'
  - 'RISK_LINE_SEQUENCE_NUMBER'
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
