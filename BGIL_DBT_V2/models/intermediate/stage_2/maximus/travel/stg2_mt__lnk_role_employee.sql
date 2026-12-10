{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_EMPLOYEE_MT: hashes PARTY_ROLE_HKEY and HASHDIFF on the stitched row (stitch_lnk_role_employee_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_lnk_role_employee_mt'
hashed_columns:
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMPLOYEE_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
