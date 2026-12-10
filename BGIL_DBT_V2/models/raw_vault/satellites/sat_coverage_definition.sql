{{ config(materialized='incremental') }}
-- Merged SAT_COVERAGE_DEFINITION: one active row per COVERAGE_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on COVERAGE_SYSTEM_HKEY = hash(COVERAGE_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). COVERAGE_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_coverage_definition, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_coverage_definition'
src_pk: 'COVERAGE_SYSTEM_HKEY'
src_extra_columns:
  - 'COVERAGE_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'COVERAGE_DESCRIPTION'
  - 'COVERAGE_NAME'
  - 'COVERAGE_PLAN_VARIANT'
  - 'COVERAGE_SEQUENCE'
  - 'EFFECTIVE_DATE'
  - 'FREE_COVER_LIMIT'
  - 'LEADING_COVER_INDICATOR'
  - 'PERIL_COVERED'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
