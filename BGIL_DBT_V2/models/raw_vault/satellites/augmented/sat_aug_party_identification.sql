{{ config(materialized='incremental') }}
-- Merged SAT_AUG_PARTY_IDENTIFICATION: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = IDENTIFICATION_TYPE_CODE_CK.
-- Keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra column for joins to the parent.
-- Loads union_aug_party_identification (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_aug_party_identification);
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{%- set yaml_metadata -%}
source_model: 'union_aug_party_identification'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
  - 'IDENTIFICATION_TYPE_CODE_CK'
src_payload:
  - 'EIA_CREDIT_REQUIRED_INDICATOR'
  - 'EIA_DETAILS_NARRATIVE'
  - 'EIA_HELD_INDICATOR'
  - 'EIA_LINKED_DATE'
  - 'EIA_REQUIRED_INDICATOR'
  - 'IDENTIFICATION_DETAILS_NARRATIVE'
  - 'IDENTIFICATION_VERIFICATION_STATUS'
  - 'NAME_AS_PER_IDENTIFICATION_DOCUMENT'
  - 'OVD_CATEGORY_OTHER_DESCRIPTION'
  - 'PAN_AADHAAR_LINKED_INDICATOR'
  - 'PASSPORT_DETAIL_DESCRIPTION'
  - 'PASSPORT_FILE_NUMBER'
  - 'PASSPORT_ISSUING_COUNTRY'
  - 'PROOF_OF_ADDRESS_OTHER_DESCRIPTION'
  - 'STATE_WISE_GSTIN_REGISTRATION_DETAILS'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_extra_columns=metadata_dict['src_extra_columns'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}
