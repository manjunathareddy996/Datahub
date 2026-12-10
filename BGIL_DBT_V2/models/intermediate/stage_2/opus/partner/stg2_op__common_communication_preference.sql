{{ config(materialized='view') }}
-- stg2 for COMMON_COMMUNICATION_PREFERENCE_OP: single source (CP_PARTNERS), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__cp_partners'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CORRESPONDENCE_LANGUAGE'
      - 'MARKETINGOPTININDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "part_id"
  PARTY_NK: "'HUB_PARTY|' || (part_id)"
  CORRESPONDENCE_LANGUAGE: "language"
  MARKETINGOPTININDICATOR: "literature"
  LOAD_DATETIME: "inc_job_updated_at"
  RECORD_SOURCE: '!CP_PARTNERS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
