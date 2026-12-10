{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_ONBOARDING_JOURNEY_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_onboarding_journey'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ONBOARDING_START_DATE'
  - 'PREVIOUS_EMPLOYER_NAME'
  - 'PRIOR_WORK_EXPERIENCE_YEARS'
  - 'APPLICATION_REJECTION_REASON'
  - 'APPOINTMENTLETTERISSUEDATE'
  - 'APPROVEDBYREFERENCE'
  - 'ASSIGNEDTOILMINDICATOR'
  - 'CALCULATORURNNUMBER'
  - 'CANDIDATE_BACKGROUND_DESCRIPTION'
  - 'CLAIMSTEAMRECOMMENDATION'
  - 'CLOSUREBYREFERENCE'
  - 'COMMUNICATIONSKILLSRATING'
  - 'DECLARATIONTEXT'
  - 'ENROLMENTFORMRECEIVEDINDICATOR'
  - 'GROUPCOMPANYSOURCEDINDICATOR'
  - 'INITIATEDBYREFERENCE'
  - 'INSURANCEBANKINGFINANCIALSERVICESEXPERIENCE'
  - 'MANDATORYDOCUMENTSUBMITTEDINDICATOR'
  - 'PREVIOUS_EMPLOYER_LOCATION'
  - 'PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE'
  - 'PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE'
  - 'PREVIOUSENGAGEMENTDETAIL'
  - 'PREVIOUS_NON_GENERAL_INSURER_NAME'
  - 'REASON_FOR_LEAVING_PREVIOUS_EMPLOYER'
  - 'REGISTEREDINDICATOR'
  - 'TRAINEDPRODUCTREFERENCE'
  - 'TRAININGREQUIREDINDICATOR'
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
