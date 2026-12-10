{{ config(materialized='view') }}
-- stg2 for SAT_LNK_PARTY_ROLE_CORE (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_lnk_party_role_core; never coalesced. Multi-active key = ROLE_CODE, ROLE_SEQUENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ROLE_CODE'
      - 'ROLE_SEQUENCE'
      - 'ROLESTATUS'
      - 'ROLE_END_DATE'
      - 'ROLE_START_DATE'
      - 'ROLE_TYPE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  ROLE_CODE: "coalesce(nullif(trim(party_function), ''),'')"
  ROLE_SEQUENCE: "'1'"
  ROLESTATUS: "cast(null as varchar)"
  ROLE_END_DATE: "cast(null as varchar)"
  ROLE_START_DATE: "cast(null as varchar)"
  ROLE_TYPE: "type_of_insured"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
