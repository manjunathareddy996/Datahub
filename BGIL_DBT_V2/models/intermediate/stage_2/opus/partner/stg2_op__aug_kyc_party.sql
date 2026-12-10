{{ config(materialized='view') }}
-- stg2 for AUG_KYC_PARTY_OP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_aug_kyc_party_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_kyc_party_op'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CONSENT_PLACE'
      - 'DOCUMENT_IMAGE_COUNT'
      - 'ENTITY_LEGAL_FORM_OTHER_DESCRIPTION'
      - 'FATHER_FIRST_NAME'
      - 'FATHER_LAST_NAME'
      - 'FATHER_MIDDLE_NAME'
      - 'FATHER_NAME_SALUTATION'
      - 'FATHER_OR_SPOUSE_NAME_TYPE_INDICATOR'
      - 'IDENTIFICATION_APPLICATION_RECEIVED_DATE'
      - 'IDENTIFICATION_APPLICATION_TYPE'
      - 'IDENTIFICATION_ISSUING_COUNTRY'
      - 'IDENTIFICATION_REGISTRY_LAST_UPDATED_DATE'
      - 'IN_PERSON_VERIFICATION_INDICATOR'
      - 'ISD_COUNTRY_CODE'
      - 'KYC_DEACTIVATION_DATE'
      - 'KYC_DEACTIVATION_REASON'
      - 'KYC_DECLARATION_PLACE'
      - 'KYC_VERSION'
      - 'LOCAL_ADDRESS_RECORD_COUNT'
      - 'MAIDEN_FIRST_NAME'
      - 'MAIDEN_LAST_NAME'
      - 'MAIDEN_MIDDLE_NAME'
      - 'MAIDEN_NAME_SALUTATION'
      - 'MOTHER_FIRST_NAME'
      - 'MOTHER_LAST_NAME'
      - 'MOTHER_MIDDLE_NAME'
      - 'MOTHER_NAME_SALUTATION'
      - 'PAN_HOLDER_CATEGORY'
      - 'PERFORM_KYC_VERIFICATION_CONSENT_INDICATOR'
      - 'RELATED_PERSON_COUNT'
      - 'RELATIVE_OR_GUARDIAN_NAME'
      - 'ROLE_DESCRIPTION_OTHERS'
      - 'USE_POA_NAME_AS_POLICY_NAME_CONSENT_INDICATOR'
      - 'USE_POI_NAME_AS_POLICY_NAME_CONSENT_INDICATOR'
      - 'VERIFICATION_MATCH_SCORE'
      - 'VERIFICATION_REQUESTED_NAME'
      - 'VERIFICATION_RESPONSE_CODE'
      - 'VERIFICATION_RESPONSE_DATE'
      - 'VERIFICATION_RESPONSE_MESSAGE'
      - 'VERIFICATION_RESULT_VALID_UNTIL_DATE'
      - 'VERIFICATION_RETURNED_NAME'
      - 'VERIFIED_AGE'
      - 'VERIFIED_CITIZENSHIP'
      - 'VERIFIED_DATE_OF_BIRTH'
      - 'VERIFIED_FATHER_NAME'
      - 'VERIFIED_FULL_NAME'
      - 'VERIFIED_GENDER_CODE'
      - 'VERIFIED_GIVEN_NAME'
      - 'VERIFIED_LEGAL_NAME'
      - 'VERIFIED_RELATIVE_NAME'
      - 'VERIFIED_SURNAME'
      - 'VERIFIED_TRADE_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
