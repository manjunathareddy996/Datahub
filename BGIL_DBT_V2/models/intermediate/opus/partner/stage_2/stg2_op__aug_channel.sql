{{ config(materialized='view') }}
-- stg2 for AUG_CHANNEL_OP: hashes DISTRIBUTION_CHANNEL_HKEY and HASHDIFF on the stitched row (stitch_aug_channel_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_channel_op'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BLOCKED_FOR_RECEIPT_INDICATOR'
      - 'FINANCE_SUB_CHANNEL_CODE'
      - 'GREEN_CHANNEL_INDICATOR'
      - 'IMDFLAG'
      - 'NEW_IMD_TYPE'
      - 'REVISED_CHANNEL_CODE'
      - 'SPECIAL_INTERMEDIARY_CODE'
      - 'SUBIMD_YN'
      - 'SUB_IMD_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
