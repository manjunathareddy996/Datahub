{{ config(materialized='view') }}
-- stg2 for SAT_RISK_HEALTH_MEMBER_MEDICAL (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_risk_health_member_medical; never coalesced. Multi-active key = CONDITION_CODE, MEMBER_REFERENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CONDITION_CODE'
      - 'MEMBER_REFERENCE'
      - 'CONDITION_DESCRIPTION'
      - 'CONDITION_NAME'
      - 'CURRENT_MEDICATION_DETAIL'
      - 'PRE_EXISTING_DISEASE_ONSET_MONTH'
      - 'PRE_EXISTING_DISEASE_ONSET_YEAR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),''))"
  CONDITION_CODE: "coalesce(nullif(trim(disease), ''),'')"
  MEMBER_REFERENCE: "coalesce(nullif(trim(w1_pol_risk_id), ''),'')"
  CONDITION_DESCRIPTION: "disease_description"
  CONDITION_NAME: "disease"
  CURRENT_MEDICATION_DETAIL: "current_medication"
  PRE_EXISTING_DISEASE_ONSET_MONTH: "ped_month"
  PRE_EXISTING_DISEASE_ONSET_YEAR: "ped_year"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
