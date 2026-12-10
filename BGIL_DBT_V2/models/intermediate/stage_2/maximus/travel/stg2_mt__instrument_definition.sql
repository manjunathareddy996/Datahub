{{ config(materialized='view') }}
-- stg2 for INSTRUMENT_DEFINITION_MT: hashes PAYMENT_INSTRUMENT_HKEY and HASHDIFF on the stitched row (stitch_instrument_definition_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_instrument_definition_mt'
hashed_columns:
  PAYMENT_INSTRUMENT_HKEY: 'PAYMENT_INSTRUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ACCOUNT_CATEGORY_CODE'
      - 'ACCOUNT_TYPE'
      - 'BANK_BRANCH_CODE'
      - 'BANK_NAME'
      - 'INSTRUMENT_STATUS'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PAYMENT_INSTRUMENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
