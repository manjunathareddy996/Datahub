{{ config(materialized='view') }}
-- stg2 for QUOTE_HEADER_MT: hashes QUOTE_HKEY and HASHDIFF on the stitched row (stitch_quote_header_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_quote_header_mt'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'LEAD_REFERENCE'
      - 'PROSPECT_REFERENCE'
      - 'QUOTE_REMARKS'
      - 'QUOTE_SOURCE'
      - 'QUOTE_STATUS'
      - 'REQUESTED_COVER_START_DATE'
      - 'REQUESTED_POLICY_TERM'
      - 'REQUESTED_SUM_INSURED'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  QUOTE_NK: "'HUB_QUOTE|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
