{{ config(materialized='view') }}
-- stg2 for PARTY_LEGAL_PANEL_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADVOCATE_TYPE'
      - 'BAR_COUNCIL_NAME'
      - 'BAR_ENROLMENT_NUMBER'
      - 'JUNIORS_COUNT'
      - 'PANEL_CATEGORY'
      - 'PENDINGCASESCOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  ADVOCATE_TYPE: "type_of_lawyer"
  BAR_COUNCIL_NAME: "enrolled_with_name_of_state_bar_association"
  BAR_ENROLMENT_NUMBER: "enrollment_id"
  JUNIORS_COUNT: "no_of_juniors"
  PANEL_CATEGORY: "category_of_appointment"
  PENDINGCASESCOUNT: "no_of_current_cases"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
