{{ config(materialized='view') }}
-- stg2 for DOCUMENT_DEFINITION_MT: hashes DOCUMENT_HKEY and HASHDIFF on the stitched row (stitch_document_definition_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_document_definition_mt'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
