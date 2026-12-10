{{ config(materialized='view') }}
-- stg2 for CLAIM_HEADER_MT: hashes CLAIM_HKEY and HASHDIFF on the stitched row (stitch_claim_header_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_header_mt'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CATASTROPHE_CODE'
      - 'CLAIM_CATEGORY'
      - 'CLAIM_HANDLER_REFERENCE'
      - 'CLAIM_REFERENCE_NUMBER'
      - 'CLAIM_STATUS'
      - 'CLAIM_SUB_STATUS'
      - 'CLAIM_TYPE'
      - 'HANDLING_ORG_UNIT_CODE'
      - 'INTIMATED_BY_ROLE'
      - 'INTIMATION_CHANNEL'
      - 'LOSS_DATE'
      - 'NOTIFICATION_DATE'
      - 'PRIORITY_CODE'
      - 'REGISTRATION_DATE'
      - 'ADD_ON_COVERS_CLAIMED'
      - 'CERTIFICATE_OF_INSURANCE_STATUS'
      - 'CLAIM_CLOSE_REASON'
      - 'CLAIM_LOCATION_CODE'
      - 'CLAIM_STATE'
      - 'CLONE_TYPE'
      - 'HEAD_OFFICE_ORG_UNIT_CODE'
      - 'LOSS_CAUSE_DESCRIPTION'
      - 'PRIMARY_CAUSE_OF_LOSS_CODE'
      - 'PRIMARY_CAUSE_OF_LOSS_DESCRIPTION'
      - 'REGISTRATION_ORG_UNIT_CODE'
      - 'REGISTRATION_TIME'
      - 'REOPENING_TYPE'
      - 'ROADSIDE_ASSISTANCE_REQUIRED_INDICATOR'
      - 'SECONDARY_CAUSE_OF_LOSS_CODE'
      - 'SECONDARY_CAUSE_OF_LOSS_DESCRIPTION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
