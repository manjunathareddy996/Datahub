{{ config(materialized='view') }}
-- stg2 for SAT_AUG_ORG_UNIT_CONTACT (Maximus Travel), source record_source: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_org_unit_contact; never coalesced. Multi-active key = CONTACT_POINT_TYPE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'up_mt__uwr_pol_off_oa_address_prop_pv__aug_sat_aug_org_unit_contact'
hashed_columns:
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CONTACT_POINT_TYPE'
      - 'ALTERNATE_MOBILE_NUMBER'
      - 'MOBILE_NUMBER'
      - 'SOCIAL_MEDIA_HANDLE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (ORG_UNIT_BK)"
  CONTACT_POINT_TYPE: "CONTACT_POINT_TYPE"
  ALTERNATE_MOBILE_NUMBER: "ALTERNATE_MOBILE_NUMBER"
  MOBILE_NUMBER: "MOBILE_NUMBER"
  SOCIAL_MEDIA_HANDLE: "SOCIAL_MEDIA_HANDLE"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!record_source'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
