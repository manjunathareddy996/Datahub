{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_DOCUMENT: old stg2_link_bjaz_t_kyc_poi_document__party_document (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stage_kyc__bjaz_t_kyc_poi_document'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  PARTY_DOCUMENT_HKEY: 'PARTY_DOCUMENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || part_id"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,''))))"
  PARTY_DOCUMENT_NK: "'LNK_PARTY_DOCUMENT|' || (part_id) || '|' || (upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,''))))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
