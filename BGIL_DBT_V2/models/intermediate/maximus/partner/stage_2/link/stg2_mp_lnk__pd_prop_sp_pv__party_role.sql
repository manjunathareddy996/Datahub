{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_ROLE: old hubfeed_party_role_lnk (maximus_partner), which read PARTY_ROLE_HKEY and PARTY_HKEY from stg2_mp__pd_prop_sp_pv.
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- PARTY_ROLE_NK is the same expression the role sats use (stg2_mp__lnk_role_investigator, stg2_mp__lnk_role_employee), so their
-- PARTY_ROLE_HKEY joins to this link. PARTY_NK is the same expression as stg2_mp_hub__pd_prop_sp_pv__party, so PARTY_HKEY joins to HUB_PARTY.
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || (foreign_key)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
