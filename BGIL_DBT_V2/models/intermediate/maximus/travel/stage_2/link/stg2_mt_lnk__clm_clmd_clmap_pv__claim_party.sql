{{ config(materialized='view') }}
-- stg2 for LNK_CLAIM_PARTY: old stg2_mt__clm_clmd_clmap_pv (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  PARTY_HKEY: 'PARTY_NK'
  CLAIM_PARTY_HKEY: 'CLAIM_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''))"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(claim_court_party_code),'') is not null then nullif(trim(claim_court_party_code), '') end),''))"
  CLAIM_PARTY_NK: "'LNK_CLAIM_PARTY|' || coalesce(nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),''),'') || '|' || coalesce(nullif(trim(case when nullif(trim(claim_court_party_code),'') is not null then nullif(trim(claim_court_party_code), '') end),''),'')"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
