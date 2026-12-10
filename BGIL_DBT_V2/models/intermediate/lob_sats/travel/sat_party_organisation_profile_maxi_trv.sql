{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_ORGANISATION_PROFILE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__party_organisation_profile'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ANNUAL_TURNOVER'
  - 'BUSINESS_REGISTRATION_DATE'
  - 'BUSINESS_REGISTRATION_NUMBER'
  - 'BUSINESS_TYPE_CODE'
  - 'DATE_OF_INCORPORATION'
  - 'INDUSTRY_CODE'
  - 'INFRASTRUCTURE_SUB_SECTOR'
  - 'LEGAL_CONSTITUTION_TYPE'
  - 'MSME_CATEGORY'
  - 'MSME_INDICATOR'
  - 'NATURE_OF_BUSINESS'
  - 'NIC_CODE'
  - 'OTHER_INDUSTRY_TYPE_DESCRIPTION'
  - 'PAID_UP_CAPITAL'
  - 'PARENT_ENTITY_NAME'
  - 'REGISTERED_BUSINESS_TRUST_INDICATOR'
  - 'REGISTERED_COMPANY_DECLARED_INDICATOR'
  - 'TRADE_NAME'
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
