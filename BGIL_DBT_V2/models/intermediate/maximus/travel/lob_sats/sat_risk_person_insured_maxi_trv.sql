{{ config(materialized='incremental') }}
-- AutomateDV sat for RISK_PERSON_INSURED_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__risk_person_insured'
src_pk: 'RISK_OBJECT_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
