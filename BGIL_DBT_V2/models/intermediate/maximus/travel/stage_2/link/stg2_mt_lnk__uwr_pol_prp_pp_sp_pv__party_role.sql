{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_ROLE: old maximus_travel lnkfeed_mt_party_role, PROPOSER leg (stg2_mt__uwr_pol_prp_pp_sp_pv: PARTY_ROLE_HKEY__PROPOSER, PARTY_HKEY__PROPOSER).
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- PARTY_ROLE_NK is the same expression the role sat uses (stg2_mt__aug_lnk_role_provider), so its PARTY_ROLE_HKEY joins to this link.
-- PARTY_NK is the same expression as stg2_mt_hub__uwr_pol_prp_pp_sp_pv__party_proposer, so PARTY_HKEY joins to HUB_PARTY.
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_prp_pp_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),''))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
