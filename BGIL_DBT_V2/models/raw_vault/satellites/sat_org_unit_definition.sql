{{ config(materialized='incremental') }}
-- Merged SAT_ORG_UNIT_DEFINITION: one active row per ORG_UNIT_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on ORG_UNIT_SYSTEM_HKEY = hash(ORG_UNIT_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). ORG_UNIT_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_org_unit_definition, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_org_unit_definition'
src_pk: 'ORG_UNIT_SYSTEM_HKEY'
src_extra_columns:
  - 'ORG_UNIT_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BRANCH_TYPE'
  - 'COST_CENTRE_CODE'
  - 'ORG_UNIT_NAME'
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
