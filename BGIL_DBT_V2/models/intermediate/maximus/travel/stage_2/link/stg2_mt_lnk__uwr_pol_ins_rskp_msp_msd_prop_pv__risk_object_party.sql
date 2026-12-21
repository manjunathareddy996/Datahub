{{ config(materialized='view') }}
-- stg2 for LNK_RISK_OBJECT_PARTY: old stg2_mt_lk__risk_object_party (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  PARTY_HKEY: 'PARTY_NK'
  RISK_OBJECT_PARTY_HKEY: 'RISK_OBJECT_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),''))"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),''))"
  RISK_OBJECT_PARTY_NK: "'LNK_RISK_OBJECT_PARTY|' || ((nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
