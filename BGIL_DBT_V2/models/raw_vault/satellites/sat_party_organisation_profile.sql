{{ config(materialized='incremental') }}
-- Merged SAT_PARTY_ORGANISATION_PROFILE: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_party_organisation_profile, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_party_organisation_profile'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ANNUAL_TURNOVER'
  - 'BUSINESS_REGISTRATION_DATE'
  - 'BUSINESS_REGISTRATION_NUMBER'
  - 'BUSINESS_TYPE_CODE'
  - 'DATE_OF_INCORPORATION'
  - 'GROUP_NAME'
  - 'INDUSTRY_CODE'
  - 'INDUSTRY_DESCRIPTION'
  - 'INFRASTRUCTURE_SUB_SECTOR'
  - 'LEGAL_CONSTITUTION_TYPE'
  - 'MSME_CATEGORY'
  - 'MSME_INDICATOR'
  - 'NATURE_OF_BUSINESS'
  - 'NIC_CODE'
  - 'NUMBEROFEMPLOYEES'
  - 'OTHER_INDUSTRY_TYPE_DESCRIPTION'
  - 'PAID_UP_CAPITAL'
  - 'PARENT_ENTITY_NAME'
  - 'REGISTERED_BUSINESS_TRUST_INDICATOR'
  - 'REGISTERED_COMPANY_DECLARED_INDICATOR'
  - 'TRADE_NAME'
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
