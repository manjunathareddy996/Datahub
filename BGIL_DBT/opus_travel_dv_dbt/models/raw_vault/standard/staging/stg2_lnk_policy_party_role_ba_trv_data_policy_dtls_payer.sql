{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL per-table stage() for SAT_LNK_POLICY_PARTY_ROLE (parent LNK_POLICY_PARTY), table 'BA_TRV_DATA_POLICY_DTLS', party key 'payer_part_id'.
-- Same party/policy keys as the matching branch of stitch_travel__lnk_policy_party, so POLICY_PARTY_HKEY resolves to a link row.
-- PARTY_ROLE_TYPE is a per-branch literal (no role-type column in Travel source). Role Sequence and the other canonical attributes are unmapped.
{%- set yaml_metadata -%}
source_model: 'stg_travel__ba_trv_data_policy_dtls'
hashed_columns:
  POLICY_PARTY_HKEY: 'POLICY_PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PARTY_ROLE_TYPE'
derived_columns:
  POLICY_PARTY_NK: "'LNK_POLICY_PARTY|' || (payer_part_id) || '|' || (trv_data_no)"
  PARTY_ROLE_TYPE: '!premium-payer'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BA_TRV_DATA_POLICY_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
