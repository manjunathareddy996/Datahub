{{ config(materialized='view') }}
-- stg2 for HUB_COVERAGE: BJAZ_MOT_COVER_EXTN (Opus Motor), a leg the mapping missed.
-- Business key = contract_id | version_no | action_code, TOP_INDICATOR = 'Y' rows only.
-- Other rows, or a NULL key part, give a NULL business key, which hashes to NULL, and automate_dv.hub drops NULL keys.
{%- set yaml_metadata -%}
source_model: 'stg_om__bjaz_mot_cover_extn'
hashed_columns:
  COVERAGE_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when top_indicator = 'Y' then contract_id || '|' || version_no || '|' || action_code end"
  PARENT_NK: "case when top_indicator = 'Y' then 'HUB_COVERAGE|' || (contract_id || '|' || version_no || '|' || action_code) end"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}

