{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_PROVIDER_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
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
      - 'DEEMPANELMENTDATE'
      - 'DELISTINGDATE'
      - 'DELISTINGINDICATOR'
      - 'EMPANELMENT_DATE'
      - 'EVALUATIONDATE'
      - 'ICUNURSECOUNT'
      - 'MOUREFERENCE'
      - 'MOU_STATUS'
      - 'NABHACCREDITEDINDICATOR'
      - 'NURSETOBEDRATIO'
      - 'NURSE_TO_PATIENT_RATIO'
      - 'PROVIDERCATEGORY'
      - 'PROVIDER_CODE'
      - 'PROVIDER_TYPE'
      - 'SERVICESCOPEDESCRIPTION'
      - 'SPECIALISATION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  DEEMPANELMENTDATE: "(deempanel_date)::timestamp_ntz"
  DELISTINGDATE: "(delisted_date)::timestamp_ntz"
  DELISTINGINDICATOR: "delisted"
  EMPANELMENT_DATE: "(empanel_date)::timestamp_ntz"
  EVALUATIONDATE: "(evaluation_date)::timestamp_ntz"
  ICUNURSECOUNT: "no_of_qualified_nurses_available_exclusively_in_icu_taking_all_the_shifts_together"
  MOUREFERENCE: "mou_documents"
  MOU_STATUS: "mou_status"
  NABHACCREDITEDINDICATOR: "nabh_certified"
  NURSETOBEDRATIO: "nursebed_ratio_no_of_qualified_and_registered_nurses_gnm_post_bsc_bsc_msc_nursing_as_proportion_of_occupied_beds"
  NURSE_TO_PATIENT_RATIO: "span_of_control_nurse_to_patient"
  PROVIDERCATEGORY: "provider_category"
  PROVIDER_CODE: "supplier_id"
  PROVIDER_TYPE: "type_of_provider"
  SERVICESCOPEDESCRIPTION: "scope_of_supplier"
  SPECIALISATION: "medical_speciality"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
