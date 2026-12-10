{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_RELATIONSHIP: old stg2_mp__pd_relparty (maximus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_relparty'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  RELATED_PARTY_HKEY: 'RELATED_PARTY_NK'
  PARTY_RELATIONSHIP_HKEY: 'PARTY_RELATIONSHIP_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (foreign_key)"
  RELATED_PARTY_NK: "'HUB_PARTY|' || (party_code)"
  PARTY_RELATIONSHIP_NK: "'LNK_PARTY_RELATIONSHIP|' || (foreign_key) || '||' || (party_code)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
