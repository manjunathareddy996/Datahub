{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_DOCUMENT_DEFINITION.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, DOCUMENT_HKEY, single-active.

-- Source: satfeed_mt_sat_document_definition, which now STITCHES the 10 feeders (stitch_incremental)
-- into one row per DOCUMENT_HKEY instead of a UNION ALL; converted automate_dv.sat -> sat_multi_source.
-- RECORD_VALID_INDICATOR removed: its only source column (ISVALID) was dropped from the source view.
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mt_sat_document_definition'
src_pk: 'DOCUMENT_HKEY'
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
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mt_sat_document_definition: 'MAXIMUS_TRAVEL'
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
                        'satfeed_mt_sat_document_definition': ['COURIER_NAME', 'DOCUMENT_DETAILS_TEXT', 'DOCUMENT_NAME', 'DOCUMENT_REFERENCE_NUMBER', 'DOCUMENT_TYPE', 'ISSUE_DATE', 'PROOF_OF_DELIVERY_NUMBER', 'RECEIVED_DATE', 'SENDER_NAME', 'SOURCE_CHANNEL', 'SPECIAL_ENCLOSURES_DETAILS', 'SPECIAL_ENCLOSURES_INDICATOR']
                    }) }}
