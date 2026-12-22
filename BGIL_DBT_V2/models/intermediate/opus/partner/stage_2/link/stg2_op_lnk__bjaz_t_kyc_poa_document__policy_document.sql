{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_DOCUMENT: old stg2_link_bjaz_t_kyc_poa_document__policy_document (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg: KYC policy number (FIELD_VALUE, FIELD_TYPE like 'POLICY%') matched to OCP_POLICY_BASES.POLICY_REF
-- (TOP_INDICATOR = 'Y') in stage_kyc_policy__bjaz_t_kyc_poa_document (hub_policy_ref), the same key HUB_POLICY is built on. No match -> NULL key -> row dropped.
{%- set yaml_metadata -%}
source_model: 'stage_kyc_policy__bjaz_t_kyc_poa_document'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  POLICY_DOCUMENT_HKEY: 'POLICY_DOCUMENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || hub_policy_ref"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,''))))"
  POLICY_DOCUMENT_NK: "'LNK_POLICY_DOCUMENT|' || hub_policy_ref || '|' || (upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,''))))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
