{{ config(materialized='view') }}
-- stg2 for PARTY_ORGANISATION_PROFILE_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_organisation_profile_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_organisation_profile_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
