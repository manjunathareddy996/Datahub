{{ config(materialized='view') }}
-- stg2 for HUB_POLICY: old leg stg2_mt_up__uwr_pol_polp_sp_pv__sat_policy_discount_loading_applied.POLICY_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_polp_sp_pv__sat_policy_discount_loading_applied'
hashed_columns:
  POLICY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "POLICY_BK"
  PARENT_NK: "'HUB_POLICY|' || (POLICY_BK)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
