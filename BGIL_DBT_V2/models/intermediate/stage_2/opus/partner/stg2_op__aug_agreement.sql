{{ config(materialized='view') }}
-- stg2 for AUG_AGREEMENT_OP: single source (BJAZ_INTERMEDIARY), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes AGREEMENT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_intermediary'
hashed_columns:
  AGREEMENT_HKEY: 'AGREEMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AGREEMENT_NATURE_OTHER_DETAIL'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "intermediary_id"
  AGREEMENT_NK: "'HUB_AGREEMENT|' || (intermediary_id)"
  AGREEMENT_NATURE_OTHER_DETAIL: "nature_of_agreement_other"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_INTERMEDIARY'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
