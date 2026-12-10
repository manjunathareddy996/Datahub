{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_AGENT_OP: single source (BJAZ_INTERMEDIARY), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_intermediary'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AGENT_CODE'
      - 'IRDAI_AGENT_LICENCE_NUMBER'
      - 'LICENCE_CATEGORY'
      - 'LICENCE_EXPIRY_DATE'
      - 'LICENCE_ISSUE_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "partner_id"
  PARTY_NK: "'HUB_PARTY|' || (partner_id)"
  AGENT_CODE: "irda_intermediary_code"
  IRDAI_AGENT_LICENCE_NUMBER: "irda_license_no"
  LICENCE_CATEGORY: "license_type"
  LICENCE_EXPIRY_DATE: "license_expiry_date"
  LICENCE_ISSUE_DATE: "license_issue_date"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_INTERMEDIARY'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
