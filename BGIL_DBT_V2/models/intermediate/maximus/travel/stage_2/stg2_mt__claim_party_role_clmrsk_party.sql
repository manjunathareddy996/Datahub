{{ config(materialized='view') }}
-- stg2 for SAT_LNK_CLAIM_PARTY_ROLE (Maximus Travel), feeder CLAIM_RISK_PARTY (CLMRSK_PARTY). Old stg2_mt__clm_clmd_clmrsk_party.
-- Multi-active: this feeder is unioned with the others in union_claim_party_role, never coalesced.
-- Key expression = the V2 link stage (stg2_mt_lnk__clm_clmd_clmrsk_party__claim_party).
-- PARTY_ROLE_TYPE = stakecode, ROLE_SEQUENCE = constant '1', as in the old build.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmrsk_party'
hashed_columns:
  CLAIM_PARTY_HKEY: 'CLAIM_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PARTY_ROLE_TYPE'
      - 'ROLE_SEQUENCE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_PARTY_NK: "'LNK_CLAIM_PARTY|' || coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''),'') || '|' || coalesce(nullif(trim(case when nullif(trim(partycode),'') is not null then nullif(trim(partycode), '') end),''),'')"
  PARTY_ROLE_TYPE: "coalesce(nullif(trim(stakecode), ''),'')"
  ROLE_SEQUENCE: "'1'"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!CLAIM_RISK_PARTY'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
