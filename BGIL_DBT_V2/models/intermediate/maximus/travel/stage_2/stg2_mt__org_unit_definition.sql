{{ config(materialized='view') }}
-- stg2 for ORG_UNIT_DEFINITION_MT: hashes ORG_UNIT_HKEY and HASHDIFF on the stitched row (stitch_org_unit_definition_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_org_unit_definition_mt'
hashed_columns:
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COST_CENTRE_CODE'
      - 'ORG_UNIT_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
