{{ config(materialized='incremental') }}
-- Merged SAT_DOCUMENT_DEFINITION: one active row per DOCUMENT_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on DOCUMENT_SYSTEM_HKEY = hash(DOCUMENT_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). DOCUMENT_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_document_definition, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_document_definition'
src_pk: 'DOCUMENT_SYSTEM_HKEY'
src_extra_columns:
  - 'DOCUMENT_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'COURIER_NAME'
  - 'DOCUMENTFORMAT'
  - 'DOCUMENT_CATEGORY'
  - 'DOCUMENT_DETAILS_TEXT'
  - 'DOCUMENT_NAME'
  - 'DOCUMENT_REFERENCE_NUMBER'
  - 'DOCUMENT_STATUS'
  - 'DOCUMENT_TYPE'
  - 'EXPIRY_DATE'
  - 'ISSUE_DATE'
  - 'PROOF_OF_DELIVERY_NUMBER'
  - 'RECEIVED_DATE'
  - 'SENDER_NAME'
  - 'SOURCE_CHANNEL'
  - 'SPECIAL_ENCLOSURES_DETAILS'
  - 'SPECIAL_ENCLOSURES_INDICATOR'
  - 'STORAGE_REFERENCE'
  - 'VERIFICATIONSTATUS'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
