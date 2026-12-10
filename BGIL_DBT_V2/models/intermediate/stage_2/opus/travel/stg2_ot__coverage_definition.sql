{{ config(materialized='view') }}
-- stg2 for COVERAGE_DEFINITION_OT: hashes COVERAGE_HKEY and HASHDIFF on the stitched row (stitch_coverage_definition_ot).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_coverage_definition_ot'
hashed_columns:
  COVERAGE_HKEY: 'COVERAGE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COVERAGE_DESCRIPTION'
      - 'COVERAGE_NAME'
      - 'FREE_COVER_LIMIT'
      - 'PERIL_COVERED'
      - 'COVERAGE_SEQUENCE'
      - 'EFFECTIVE_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  COVERAGE_NK: "'HUB_COVERAGE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
