{{ config(materialized='view') }}
-- stg2 for SAT_AUG_PARTY_CONTACT_ADDRESS_LINK (Maximus Partner), source pd_prop_sp_pv: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_party_contact_address_link; never coalesced. Multi-active key = ADDRESS_USAGE_TYPE_CK.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_USAGE_TYPE_CK'
      - 'SAME_AS_CORRESPONDENCE_ADDRESS_INDICATOR'
      - 'ADDRESS_PROOF_EFFECTIVE_DATE'
      - 'SAME_AS_POLICY_ADDRESS_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  ADDRESS_USAGE_TYPE_CK: "cast(null as varchar)"
  SAME_AS_CORRESPONDENCE_ADDRESS_INDICATOR: "flag_indicating_if_current_permanent_overseas_address_is_same_as_correspondence_local_address"
  ADDRESS_PROOF_EFFECTIVE_DATE: "cast(null as varchar)"
  SAME_AS_POLICY_ADDRESS_INDICATOR: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!pd_prop_sp_pv'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
