{{ config(materialized='view') }}
-- stg2 for PARTY_ONBOARDING_JOURNEY_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_onboarding_journey_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_onboarding_journey_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
