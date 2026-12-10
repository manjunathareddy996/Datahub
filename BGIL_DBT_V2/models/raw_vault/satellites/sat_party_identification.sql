{{ config(materialized='incremental') }}
-- Merged SAT_PARTY_IDENTIFICATION: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_party_identification, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_party_identification'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'AADHAAR_NUMBER'
  - 'AADHAAR_VERIFICATION_STATUS'
  - 'ADDRESSPROOFTYPE'
  - 'AGE_PROOF_TYPE'
  - 'CIN_NUMBER'
  - 'CKYCNUMBER'
  - 'DRIVING_LICENCE_EXPIRY_DATE'
  - 'DRIVING_LICENCE_NUMBER'
  - 'EIAACCOUNTDETAILS'
  - 'EIA_AVAILABLE_INDICATOR'
  - 'EIA_CREDIT_REQUIRED_INDICATOR'
  - 'EIA_LINKED_DATE'
  - 'EIA_NUMBER'
  - 'EIA_REQUIRED_INDICATOR'
  - 'FORM60INDICATOR'
  - 'GSTIN'
  - 'GST_REGISTRATION_STATUS'
  - 'GST_TAXPAYER_TYPE'
  - 'IDENTIFICATION_EXPIRY_DATE'
  - 'IDENTIFICATION_ISSUE_DATE'
  - 'IDENTIFICATION_ISSUING_AUTHORITY'
  - 'IDENTIFICATION_NUMBER'
  - 'IDENTIFICATION_TYPE_CODE'
  - 'IDENTIFICATION_VERIFIED_INDICATOR'
  - 'INSURANCEREPOSITORYNAME'
  - 'NAMEASPERIDENTIFICATION'
  - 'NREGA_CARD_NUMBER'
  - 'OVDCATEGORYOTHERDETAIL'
  - 'OVD_CATEGORY'
  - 'PAN_NUMBER'
  - 'PAN_VERIFICATION_STATUS'
  - 'PASSPORTEXPIRYDATE'
  - 'PASSPORT_FILE_NUMBER'
  - 'PASSPORT_ISSUING_COUNTRY'
  - 'PASSPORT_NUMBER'
  - 'TAN_NUMBER'
  - 'VATREGISTRATIONNUMBER'
  - 'VOTER_ID_NUMBER'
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
