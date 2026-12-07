{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns DATE_OF_BIRTH (was stg2_aug_risk_person_insured_bjaz_trv_loader_data_member4).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_RISK_PERSON_INSURED, table 'BJAZ_TRV_LOADER_DATA', traveller MEMBER4.

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_loader_data'
hashed_columns:
  RISK_OBJECT_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
      - 'GENDER'
      - 'INSURED_MEMBER_NAME'
      - 'RELATIONSHIP_TO_PROPOSER'
      - 'DATE_OF_BIRTH'
derived_columns:
  PARENT_BK: "policy_ref || '|MEMBER4'"
  PARENT_NK: "'HUB_RISK_OBJECT|' || (policy_ref || '|MEMBER4')"
  PRE_EXISTING_DISEASE_DESCRIPTION: 'member4desease'
  GENDER: 'member4gender'
  INSURED_MEMBER_NAME: 'member4name'
  RELATIONSHIP_TO_PROPOSER: 'member4relation'
  DATE_OF_BIRTH: 'member4dob'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_LOADER_DATA'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
