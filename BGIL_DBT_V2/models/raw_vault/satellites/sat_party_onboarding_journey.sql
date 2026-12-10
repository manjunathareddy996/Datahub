{{ config(materialized='incremental') }}
-- Merged SAT_PARTY_ONBOARDING_JOURNEY: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_party_onboarding_journey, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_party_onboarding_journey'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'APPLICATION_REJECTION_REASON'
  - 'APPOINTMENTLETTERISSUEDATE'
  - 'APPOINTMENT_CATEGORY'
  - 'APPOINTMENT_ISSUE_DATE'
  - 'APPROVEDBYREFERENCE'
  - 'ASSIGNEDTOILMINDICATOR'
  - 'CALCULATORURNNUMBER'
  - 'CANDIDATE_BACKGROUND_DESCRIPTION'
  - 'CANDIDATE_BACKGROUND_SUMMARY'
  - 'CLAIMSTEAMRECOMMENDATION'
  - 'CLOSUREBYREFERENCE'
  - 'COMMUNICATIONSKILLSRATING'
  - 'DECLARATIONTEXT'
  - 'ENROLMENTFORMRECEIVEDINDICATOR'
  - 'EXAMINATION_REFERENCE'
  - 'GROUPCOMPANYSOURCEDINDICATOR'
  - 'INITIATEDBYREFERENCE'
  - 'INSURANCEBANKINGFINANCIALSERVICESEXPERIENCE'
  - 'IRDA_CODE_EXAMINATION_DETAILS'
  - 'MANDATORYDOCUMENTSUBMITTEDINDICATOR'
  - 'ONBOARDING_START_DATE'
  - 'PARTY_DECLARATION_TEXT'
  - 'PREVIOUSENGAGEMENTDETAIL'
  - 'PREVIOUS_EMPLOYER_LOCATION'
  - 'PREVIOUS_EMPLOYER_NAME'
  - 'PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE'
  - 'PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE'
  - 'PREVIOUS_NON_GENERAL_INSURER_NAME'
  - 'PRIOR_FINANCIAL_SECTOR_EXPERIENCE'
  - 'PRIOR_WORK_EXPERIENCE_YEARS'
  - 'REASON_FOR_LEAVING_PREVIOUS_EMPLOYER'
  - 'REGISTEREDINDICATOR'
  - 'RESIGNATION_ACCEPTANCE_DATE'
  - 'RESIGNATION_SUBMISSION_DATE'
  - 'TRAINEDPRODUCTREFERENCE'
  - 'TRAININGREQUIREDINDICATOR'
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
