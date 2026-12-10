{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_IDENTIFICATION_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_identification'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'AADHAAR_NUMBER'
  - 'AADHAAR_VERIFICATION_STATUS'
  - 'AGE_PROOF_TYPE'
  - 'CIN_NUMBER'
  - 'DRIVING_LICENCE_EXPIRY_DATE'
  - 'DRIVING_LICENCE_NUMBER'
  - 'EIA_NUMBER'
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
  - 'NREGA_CARD_NUMBER'
  - 'OVD_CATEGORY'
  - 'PAN_NUMBER'
  - 'PAN_VERIFICATION_STATUS'
  - 'PASSPORTEXPIRYDATE'
  - 'PASSPORT_NUMBER'
  - 'TAN_NUMBER'
  - 'VOTER_ID_NUMBER'
  - 'CKYCNUMBER'
  - 'ADDRESSPROOFTYPE'
  - 'EIAACCOUNTDETAILS'
  - 'EIA_AVAILABLE_INDICATOR'
  - 'EIA_CREDIT_REQUIRED_INDICATOR'
  - 'EIA_LINKED_DATE'
  - 'EIA_REQUIRED_INDICATOR'
  - 'NAMEASPERIDENTIFICATION'
  - 'OVDCATEGORYOTHERDETAIL'
  - 'PASSPORT_FILE_NUMBER'
  - 'PASSPORT_ISSUING_COUNTRY'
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
