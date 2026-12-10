{{ config(materialized='view') }}
-- stg2 for SAT_AUG_DOCUMENT_CHECKLIST (Maximus Travel), source NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_document_checklist; never coalesced. Multi-active key = REQUIRED_DOCUMENT_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clma_msp_msd_prop_pv'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'REQUIRED_DOCUMENT_TYPE'
      - 'REQUIREMENT_RESPONSE_TEXT'
      - 'REQUIREMENT_SOUGHT_FROM'
      - 'REQUIREMENT_STATUS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),''))"
  REQUIRED_DOCUMENT_TYPE: "coalesce(nullif(trim(requirement_type_name), ''),'')"
  REQUIREMENT_RESPONSE_TEXT: "response"
  REQUIREMENT_SOUGHT_FROM: "required_from"
  REQUIREMENT_STATUS: "requirement_status"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
