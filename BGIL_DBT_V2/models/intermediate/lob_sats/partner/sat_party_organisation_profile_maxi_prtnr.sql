{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_ORGANISATION_PROFILE_MAXI_PRTNR (Maximus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mp__party_organisation_profile'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ANNUAL_TURNOVER'
  - 'BUSINESS_REGISTRATION_NUMBER'
  - 'DATE_OF_INCORPORATION'
  - 'GROUP_NAME'
  - 'INDUSTRY_CODE'
  - 'INDUSTRY_DESCRIPTION'
  - 'LEGAL_CONSTITUTION_TYPE'
  - 'MSME_CATEGORY'
  - 'MSME_INDICATOR'
  - 'NATURE_OF_BUSINESS'
  - 'NUMBEROFEMPLOYEES'
  - 'PAID_UP_CAPITAL'
  - 'PARENT_ENTITY_NAME'
  - 'ALTERNATELOCATIONDETAILS'
  - 'BUSINESS_DESCRIPTION'
  - 'BUSINESSSECTORCODE'
  - 'CLIENTGEOGRAPHY'
  - 'COORDINATINGOFFICEADDRESS'
  - 'CREDITLIMITCINNUMBER'
  - 'DEDICATEDSTAFFCOUNTFORINSURER'
  - 'DEDICATEDTEAMLEADERCOUNTFORINSURER'
  - 'GOVERNMENTBODYTYPE'
  - 'INFRASTRUCTURE_SUB_SECTOR'
  - 'OTHERRELATEDENTITIES'
  - 'OWNERSHIPTYPE'
  - 'REGISTERED_BUSINESS_TRUST_INDICATOR'
  - 'REGISTERED_COMPANY_INDICATOR'
  - 'REPRESENTED_BUSINESS_NAME'
  - 'TOTALTEAMLEADERCOUNT'
  - 'TOTALTEAMSTRENGTH'
  - 'YEAROFESTABLISHMENT'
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
