{{ config(materialized='view') }}
-- stg2 for POLICY_GROUP_MT: single source (NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes POLICY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_polp_sp_pv'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CHILD_POLICY_PLAN_CODE'
      - 'EMPLOYER_ORGANISATION_NAME'
      - 'GLOBAL_ACCOUNT_INDICATOR'
      - 'GROUP_NAME'
      - 'GROUP_TYPE'
      - 'INSURED_EMPLOYEE_CODE'
      - 'PROGRAMME_IDENTIFIER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  GROUP_TYPE: "nature_of_groups"
  CHILD_POLICY_PLAN_CODE: "child_policy_plan"
  EMPLOYER_ORGANISATION_NAME: "employee_company"
  GLOBAL_ACCOUNT_INDICATOR: "global_account_policy"
  GROUP_NAME: "group_name"
  INSURED_EMPLOYEE_CODE: "employee_code"
  PROGRAMME_IDENTIFIER: "program_id"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
