{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_PREFERENCE_PROFILE_MP: single source (pd_prop_sp_pv), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ELECTRONIC_POLICY_ISSUANCE_PREFERENCE_INDICATOR'
      - 'PREFERREDLOCATION'
      - 'PROPAGATE_CONTACT_UPDATE_TO_ALL_POLICIES_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  ELECTRONIC_POLICY_ISSUANCE_PREFERENCE_INDICATOR: "issue_all_policies_in_electronic_format"
  PREFERREDLOCATION: "preferred_location"
  PROPAGATE_CONTACT_UPDATE_TO_ALL_POLICIES_INDICATOR: "update_contact_details_in_all_policies"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!pd_prop_sp_pv'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
