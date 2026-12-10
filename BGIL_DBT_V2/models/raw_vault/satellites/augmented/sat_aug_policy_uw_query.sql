{{ config(materialized='incremental') }}
-- Merged SAT_AUG_POLICY_UW_QUERY: one active row per POLICY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_policy_uw_query, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_policy_uw_query'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'QUERY_CODE'
  - 'QUERY_DESCRIPTION'
  - 'QUERY_REPLY_TEXT'
  - 'QUERY_STATUS'
  - 'QUERY_TYPE'
  - 'RAISED_BY_ROLE'
  - 'RAISED_BY_USER_REFERENCE'
  - 'REPLIED_BY_ROLE'
  - 'REPLIED_BY_USER_REFERENCE'
  - 'REPLY_DATE_TIME'
  - 'SERVICE_REQUEST_NUMBER'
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
