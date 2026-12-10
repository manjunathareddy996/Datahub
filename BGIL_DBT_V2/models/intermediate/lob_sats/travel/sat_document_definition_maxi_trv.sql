{{ config(materialized='incremental') }}
-- AutomateDV sat for DOCUMENT_DEFINITION_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__document_definition'
src_pk: 'DOCUMENT_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'COURIER_NAME'
  - 'DOCUMENT_DETAILS_TEXT'
  - 'DOCUMENT_NAME'
  - 'DOCUMENT_REFERENCE_NUMBER'
  - 'DOCUMENT_TYPE'
  - 'ISSUE_DATE'
  - 'PROOF_OF_DELIVERY_NUMBER'
  - 'RECEIVED_DATE'
  - 'SENDER_NAME'
  - 'SOURCE_CHANNEL'
  - 'SPECIAL_ENCLOSURES_DETAILS'
  - 'SPECIAL_ENCLOSURES_INDICATOR'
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
