{{ config(materialized='view') }}
-- stg2 for HUB_PARTY: old leg stg2_mt_up__uwr_pol_ins_mbr_pa_address_prop_pv__sat_common_contact.PARTY_BK__INSURED_MEMBER
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_ins_mbr_pa_address_prop_pv__sat_common_contact'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "PARTY_BK__INSURED_MEMBER"
  PARENT_NK: "'HUB_PARTY|' || (PARTY_BK__INSURED_MEMBER)"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
