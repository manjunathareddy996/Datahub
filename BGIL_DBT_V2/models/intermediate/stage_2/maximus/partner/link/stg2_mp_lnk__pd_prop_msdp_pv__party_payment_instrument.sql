{{ config(materialized='view') }}
-- stg2 for LNK_PARTY_PAYMENT_INSTRUMENT: old stg2_mp_lk__party_payment_instrument (maximus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_msdp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  PAYMENT_INSTRUMENT_HKEY: 'PAYMENT_INSTRUMENT_NK'
  PARTY_PAYMENT_INSTRUMENT_HKEY: 'PARTY_PAYMENT_INSTRUMENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (foreign_key)"
  PAYMENT_INSTRUMENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || ('HUB_PAYMENT_INSTRUMENT|' || foreign_key)"
  PARTY_PAYMENT_INSTRUMENT_NK: "'LNK_PARTY_PAYMENT_INSTRUMENT|' || ((foreign_key)) || '|' || (('HUB_PAYMENT_INSTRUMENT|' || foreign_key))"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
