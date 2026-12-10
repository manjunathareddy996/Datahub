{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_HEADER: one active row per CLAIM_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_claim_header, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_header'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADD_ON_COVERS_CLAIMED'
  - 'CATASTROPHE_CODE'
  - 'CERTIFICATE_OF_INSURANCE_STATUS'
  - 'CLAIM_CATEGORY'
  - 'CLAIM_CLOSE_REASON'
  - 'CLAIM_HANDLER_REFERENCE'
  - 'CLAIM_LOCATION_CODE'
  - 'CLAIM_REFERENCE_NUMBER'
  - 'CLAIM_STATE'
  - 'CLAIM_STATUS'
  - 'CLAIM_SUB_STATUS'
  - 'CLAIM_TYPE'
  - 'CLONE_TYPE'
  - 'HANDLING_ORG_UNIT_CODE'
  - 'HEAD_OFFICE_ORG_UNIT_CODE'
  - 'INTIMATED_BY_ROLE'
  - 'INTIMATION_CHANNEL'
  - 'LOSS_CAUSE_DESCRIPTION'
  - 'LOSS_DATE'
  - 'NOTIFICATION_DATE'
  - 'PRIMARY_CAUSE_OF_LOSS_CODE'
  - 'PRIMARY_CAUSE_OF_LOSS_DESCRIPTION'
  - 'PRIORITY_CODE'
  - 'REGISTRATION_DATE'
  - 'REGISTRATION_ORG_UNIT_CODE'
  - 'REGISTRATION_TIME'
  - 'REOPENING_TYPE'
  - 'ROADSIDE_ASSISTANCE_REQUIRED_INDICATOR'
  - 'SECONDARY_CAUSE_OF_LOSS_CODE'
  - 'SECONDARY_CAUSE_OF_LOSS_DESCRIPTION'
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
