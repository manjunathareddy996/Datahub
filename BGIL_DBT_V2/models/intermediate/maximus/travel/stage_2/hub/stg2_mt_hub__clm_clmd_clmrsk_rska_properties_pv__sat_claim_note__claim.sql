{{ config(materialized='view') }}
-- stg2 for HUB_CLAIM: old leg stg2_mt_up__clm_clmd_clmrsk_rska_properties_pv__sat_claim_note.CLAIM_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'up_mt__clm_clmd_clmrsk_rska_properties_pv__sat_claim_note'
hashed_columns:
  CLAIM_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "CLAIM_BK"
  PARENT_NK: "'HUB_CLAIM|' || (CLAIM_BK)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
