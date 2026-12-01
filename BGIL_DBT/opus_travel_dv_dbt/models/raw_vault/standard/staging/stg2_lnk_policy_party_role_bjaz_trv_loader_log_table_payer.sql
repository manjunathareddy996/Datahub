{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL per-table stage() for SAT_LNK_POLICY_PARTY_ROLE (parent LNK_POLICY_PARTY), table 'BJAZ_TRV_LOADER_LOG_TABLE', party key 'premiumpayerid'.
-- Same party/policy keys as the matching branch of stitch_travel__lnk_policy_party, so POLICY_PARTY_HKEY resolves to a link row.
-- PARTY_ROLE_TYPE is a per-branch literal (no role-type column in Travel source). Role Sequence and the other canonical attributes are unmapped.
{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_loader_log_table'
hashed_columns:
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PARTY_ROLE_TYPE'
derived_columns:
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || (premiumpayerid) || '|' || (policynumber)"
  PARTY_ROLE_TYPE: '!premium-payer'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_LOADER_LOG_TABLE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
