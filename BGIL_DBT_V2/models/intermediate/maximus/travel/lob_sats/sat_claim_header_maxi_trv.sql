{{ config(materialized='incremental') }}
-- AutomateDV sat for CLAIM_HEADER_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__claim_header'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
