{{ config(materialized='view') }}
-- stg2 for DOCUMENT_DEFINITION_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_DOCUMENT_DETAIL), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes DOCUMENT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_doc'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DOCUMENT_NAME'
      - 'DOCUMENT_TYPE'
      - 'ISSUE_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "document_id"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (document_id)"
  DOCUMENT_NAME: "document_name"
  DOCUMENT_TYPE: "document_type"
  ISSUE_DATE: "(document_generation_date)::timestamp_ntz"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_DOCUMENT_DETAIL'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
