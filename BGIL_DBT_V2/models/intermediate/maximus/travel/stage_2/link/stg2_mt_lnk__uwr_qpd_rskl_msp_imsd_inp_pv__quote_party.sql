{{ config(materialized='view') }}
-- stg2 for LNK_QUOTE_PARTY: old stg2_mt_lk__quote_party (maximus_travel)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  PARTY_HKEY: 'PARTY_NK'
  QUOTE_PARTY_HKEY: 'QUOTE_PARTY_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),''))"
  QUOTE_PARTY_NK: "'LNK_QUOTE_PARTY|' || ((nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))) || '|' || ((nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
