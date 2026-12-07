{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER+KYC STANDARD-MODEL sat() for SAT_DOCUMENT_DEFINITION (HUB_DOCUMENT grain) -- stitch-backed, 3 table(s).
-- Source: stg2_document_definition_partner (ONE stg2 over stitch_document_definition, which stitches
-- BJAZ_T_KYC_OCR, BJAZ_T_KYC_POA_DOCUMENT and BJAZ_T_KYC_POI_DOCUMENT into one row per document key).
-- This replaces the former union of 3 per-table stg2s, where POA and POI wrote the same key and
-- one load overwrote the other.
-- Shared table (OPUS + MAXIMUS partner): uses custom sat_multi_source instead of automate_dv.sat.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_document_definition_partner'
src_pk: 'DOCUMENT_HKEY'
src_payload:
  - 'DOCUMENT_CATEGORY'
  - 'DOCUMENTFORMAT'
  - 'DOCUMENT_NAME'
  - 'DOCUMENT_REFERENCE_NUMBER'
  - 'DOCUMENT_STATUS'
  - 'DOCUMENT_TYPE'
  - 'EXPIRY_DATE'
  - 'STORAGE_REFERENCE'
  - 'VERIFICATIONSTATUS'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_document_definition_partner: 'OPUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_document_definition_partner': ['DOCUMENT_CATEGORY', 'DOCUMENTFORMAT', 'DOCUMENT_NAME', 'DOCUMENT_REFERENCE_NUMBER', 'DOCUMENT_STATUS', 'DOCUMENT_TYPE', 'EXPIRY_DATE', 'STORAGE_REFERENCE', 'VERIFICATIONSTATUS']
                    }) }}
