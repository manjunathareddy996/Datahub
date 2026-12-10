{{ config(materialized='incremental') }}
-- Merged SAT_AUG_CHANNEL: one active row per DISTRIBUTION_CHANNEL_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on DISTRIBUTION_CHANNEL_SYSTEM_HKEY = hash(DISTRIBUTION_CHANNEL_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). DISTRIBUTION_CHANNEL_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_channel, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_channel'
src_pk: 'DISTRIBUTION_CHANNEL_SYSTEM_HKEY'
src_extra_columns:
  - 'DISTRIBUTION_CHANNEL_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BLOCKED_FOR_RECEIPT_INDICATOR'
  - 'FINANCE_SUB_CHANNEL_CODE'
  - 'GREEN_CHANNEL_INDICATOR'
  - 'IMDFLAG'
  - 'NEW_IMD_TYPE'
  - 'REVISED_CHANNEL_CODE'
  - 'SPECIAL_INTERMEDIARY_CODE'
  - 'SUBIMD_YN'
  - 'SUB_IMD_CODE'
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
