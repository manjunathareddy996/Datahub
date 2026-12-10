{{ config(materialized='incremental') }}
-- Merged SAT_AUG_KYC_PARTY: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_kyc_party, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_kyc_party'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
