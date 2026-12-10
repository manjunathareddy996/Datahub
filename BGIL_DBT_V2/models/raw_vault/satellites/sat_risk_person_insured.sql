{{ config(materialized='incremental') }}
-- Merged SAT_RISK_PERSON_INSURED: one active row per RISK_OBJECT_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on RISK_OBJECT_SYSTEM_HKEY = hash(RISK_OBJECT_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). RISK_OBJECT_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_risk_person_insured, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_risk_person_insured'
src_pk: 'RISK_OBJECT_SYSTEM_HKEY'
src_extra_columns:
  - 'RISK_OBJECT_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ALCOHOL_USE_INDICATOR'
  - 'DATE_OF_BIRTH'
  - 'EMPLOYEE_NUMBER'
  - 'GENDER'
  - 'GOOD_HEALTH_DECLARATION_INDICATOR'
  - 'INSURED_MEMBER_NAME'
  - 'INSURED_SAME_AS_POLICYHOLDER_INDICATOR'
  - 'MEDICAL_CHECK_REQUIRED_INDICATOR'
  - 'MEMBER_TYPE'
  - 'NOMINEE_DETAILS'
  - 'OTHER_INSURANCE_HELD_DETAIL'
  - 'PREVIOUS_CLAIM_DECLARATION_DETAIL'
  - 'PRE_EXISTING_DISEASE_DESCRIPTION'
  - 'PRE_EXISTING_DISEASE_INDICATOR'
  - 'RECREATIONAL_DRUG_USE_INDICATOR'
  - 'RELATIONSHIP_TO_PRIMARY_INSURED'
  - 'RELATIONSHIP_TO_PROPOSER'
  - 'SMOKER_INDICATOR'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
