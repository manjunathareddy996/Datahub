{{ config(materialized='incremental') }}

-- TRAVEL STANDARD-MODEL sat() for SAT_RISK_PERSON_INSURED (parent HUB_RISK_OBJECT).

-- MERGED: includes the former SAT_AUG_RISK_PERSON_INSURED columns (DATE_OF_BIRTH).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_risk_person_insured_bjaz_trv_loader_data_member1'
  - 'stg2_risk_person_insured_bjaz_trv_loader_data_member2'
  - 'stg2_risk_person_insured_bjaz_trv_loader_data_member3'
  - 'stg2_risk_person_insured_bjaz_trv_loader_data_member4'
  - 'stg2_risk_person_insured_bjaz_trv_loader_data_member5'
src_pk: 'RISK_OBJECT_HKEY'
src_payload:
  - 'GENDER'
  - 'INSURED_MEMBER_NAME'
  - 'PRE_EXISTING_DISEASE_DESCRIPTION'
  - 'RELATIONSHIP_TO_PROPOSER'
  - 'DATE_OF_BIRTH'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_risk_person_insured_bjaz_trv_loader_data_member1: 'OPUS_TRAVEL'
  stg2_risk_person_insured_bjaz_trv_loader_data_member2: 'OPUS_TRAVEL'
  stg2_risk_person_insured_bjaz_trv_loader_data_member3: 'OPUS_TRAVEL'
  stg2_risk_person_insured_bjaz_trv_loader_data_member4: 'OPUS_TRAVEL'
  stg2_risk_person_insured_bjaz_trv_loader_data_member5: 'OPUS_TRAVEL'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map']) }}
