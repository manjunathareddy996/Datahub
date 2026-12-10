{{ config(materialized='view') }}
-- stg2 for RISK_PERSON_INSURED_MT: hashes RISK_OBJECT_HKEY and HASHDIFF on the stitched row (stitch_risk_person_insured_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_risk_person_insured_mt'
hashed_columns:
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'INSURED_MEMBER_NAME'
      - 'MEMBER_TYPE'
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
      - 'PRE_EXISTING_DISEASE_INDICATOR'
      - 'SMOKER_INDICATOR'
      - 'ALCOHOL_USE_INDICATOR'
      - 'EMPLOYEE_NUMBER'
      - 'GOOD_HEALTH_DECLARATION_INDICATOR'
      - 'INSURED_SAME_AS_POLICYHOLDER_INDICATOR'
      - 'MEDICAL_CHECK_REQUIRED_INDICATOR'
      - 'NOMINEE_DETAILS'
      - 'OTHER_INSURANCE_HELD_DETAIL'
      - 'PREVIOUS_CLAIM_DECLARATION_DETAIL'
      - 'RECREATIONAL_DRUG_USE_INDICATOR'
      - 'RELATIONSHIP_TO_PRIMARY_INSURED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
