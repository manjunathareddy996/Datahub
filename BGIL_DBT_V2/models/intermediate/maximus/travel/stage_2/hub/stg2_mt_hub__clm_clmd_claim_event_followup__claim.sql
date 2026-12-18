{{ config(materialized='view') }}
-- stg2 for HUB_CLAIM: old leg stg2_mt__clm_clmd_claim_event_followup.CLAIM_HKEY
-- A NULL business key hashes to NULL and automate_dv.hub drops it.
-- Reads the stg1 directly: FOREIGN_KEY is the claim number itself (= CLM_CLMD.CLAIMNO), so the old resolver
-- (left join to stg_mt__clm_clmd on foreign_key for w0_claimno, key = coalesce(w0_claimno, foreign_key)) is dropped.
{%- set yaml_metadata -%}
source_model: 'stg_mt__clm_clmd_claim_event_followup'
hashed_columns:
  CLAIM_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),'')"
  PARENT_NK: "'HUB_CLAIM|' || (nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
