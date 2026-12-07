{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_RISK_PERSON_INSURED.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- src_pk, grain and src_cdk are the SIBLING's exactly (BUILD_RULES 7.2 / 7.7). The
-- sibling builds this satellite on its standard track; where this map asks for a grain
-- the sibling does not carry, the SIBLING WINS and the difference is a modeller item
-- in the build report -- it is not resolved here.

-- MERGED: includes the former SAT_AUG_RISK_PERSON_INSURED payload (ALCOHOL_USE_INDICATOR, EMPLOYEE_NUMBER, GOOD_HEALTH_DECLARATION_INDICATOR, INSURED_SAME_AS_POLICYHOLDER_INDICATOR, MEDICAL_CHECK_REQUIRED_INDICATOR, NOMINEE_DETAILS, OTHER_INSURANCE_HELD_DETAIL, PREVIOUS_CLAIM_DECLARATION_DETAIL, RECREATIONAL_DRUG_USE_INDICATOR, RELATIONSHIP_TO_PRIMARY_INSURED).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_risk_person_insured'
src_pk: 'RISK_OBJECT_HKEY'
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
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                      src_payload=metadata_dict['src_payload'],
                      src_hashdiff=metadata_dict['src_hashdiff'],
                      src_ldts=metadata_dict['src_ldts'],
                      src_source=metadata_dict['src_source'],
                      source_model=metadata_dict['source_model']) }}
