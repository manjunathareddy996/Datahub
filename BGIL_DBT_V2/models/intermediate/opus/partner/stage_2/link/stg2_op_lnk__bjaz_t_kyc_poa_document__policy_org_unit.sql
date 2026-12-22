{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_ORG_UNIT: old stg2_link_bjaz_t_kyc_poa_document__policy_org_unit (opus_partner)
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg keyed on the policy number, the same key HUB_POLICY is built on (hub_policy_ref from stage_kyc_policy__bjaz_t_kyc_poa_document); it was FIELD_VALUE (FIELD_TYPE like 'POLICY%').
-- FIELD_VALUE is matched to OCP_POLICY_BASES.POLICY_REF (TOP_INDICATOR = 'Y'). No match -> NULL key -> row dropped.
{%- set yaml_metadata -%}
source_model: 'stage_kyc_policy__bjaz_t_kyc_poa_document'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  POLICY_ORG_UNIT_HKEY: 'POLICY_ORG_UNIT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || hub_policy_ref"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (upper(trim(business_unit)))"
  POLICY_ORG_UNIT_NK: "'LNK_POLICY_ORG_UNIT|' || hub_policy_ref || '|' || (upper(trim(business_unit)))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
