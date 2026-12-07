{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_PARTY_ONBOARDING_JOURNEY.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, PARTY_HKEY, single-active.

-- MERGED: includes the former SAT_AUG_PARTY_ONBOARDING_JOURNEY payload (APPLICATION_REJECTION_REASON, APPOINTMENT_CATEGORY, APPOINTMENT_ISSUE_DATE, CANDIDATE_BACKGROUND_SUMMARY, IRDA_CODE_EXAMINATION_DETAILS, PARTY_DECLARATION_TEXT, PREVIOUS_EMPLOYER_LOCATION, PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE, PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE, PREVIOUS_NON_GENERAL_INSURER_NAME, PRIOR_FINANCIAL_SECTOR_EXPERIENCE, REASON_FOR_LEAVING_PREVIOUS_EMPLOYER, RESIGNATION_ACCEPTANCE_DATE, RESIGNATION_SUBMISSION_DATE).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_party_onboarding_journey'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'EXAMINATION_REFERENCE'
  - 'ONBOARDING_START_DATE'
  - 'PREVIOUS_EMPLOYER_NAME'
  - 'PRIOR_WORK_EXPERIENCE_YEARS'
  - 'APPLICATION_REJECTION_REASON'
  - 'APPOINTMENT_CATEGORY'
  - 'APPOINTMENT_ISSUE_DATE'
  - 'CANDIDATE_BACKGROUND_SUMMARY'
  - 'IRDA_CODE_EXAMINATION_DETAILS'
  - 'PARTY_DECLARATION_TEXT'
  - 'PREVIOUS_EMPLOYER_LOCATION'
  - 'PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE'
  - 'PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE'
  - 'PREVIOUS_NON_GENERAL_INSURER_NAME'
  - 'PRIOR_FINANCIAL_SECTOR_EXPERIENCE'
  - 'REASON_FOR_LEAVING_PREVIOUS_EMPLOYER'
  - 'RESIGNATION_ACCEPTANCE_DATE'
  - 'RESIGNATION_SUBMISSION_DATE'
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
