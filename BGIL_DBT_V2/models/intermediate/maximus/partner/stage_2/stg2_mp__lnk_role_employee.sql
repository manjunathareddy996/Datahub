{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_EMPLOYEE_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_ROLE_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DEPARTMENT'
      - 'EMPLOYEE_CODE'
      - 'FUNCTION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "foreign_key"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || (foreign_key)"
  DEPARTMENT: "department"
  EMPLOYEE_CODE: "employee_code"
  FUNCTION: "function"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
