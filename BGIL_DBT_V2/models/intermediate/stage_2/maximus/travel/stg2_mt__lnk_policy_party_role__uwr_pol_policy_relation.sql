{{ config(materialized='view') }}
-- stg2 for SAT_LNK_POLICY_PARTY_ROLE (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_RELATION: multi-active, so no stitch.
-- Unioned with the other sources in union_lnk_policy_party_role; never coalesced. Multi-active key = ROLE_SEQUENCE, PARTY_ROLE_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_policy_relation'
hashed_columns:
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ROLE_SEQUENCE'
      - 'PARTY_ROLE_TYPE'
      - 'PRIMARY_INDICATOR'
      - 'ATTRIBUTION_PERCENTAGE'
      - 'ROLE_EFFECTIVE_DATE'
      - 'ROLE_END_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''),'') || '|' || coalesce(nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),''),''))"
  ROLE_SEQUENCE: "'1'"
  PARTY_ROLE_TYPE: "coalesce(nullif(trim(stake_code), ''),'')"
  PRIMARY_INDICATOR: "cast(null as varchar)"
  ATTRIBUTION_PERCENTAGE: "party_share_percentage"
  ROLE_EFFECTIVE_DATE: "cast(null as varchar)"
  ROLE_END_DATE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_RELATION'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
