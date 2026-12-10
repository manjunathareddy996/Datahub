{{ config(materialized='view') }}
-- stg2 for POLICY_TAX_BREAKUP_MT: hashes POLICY_HKEY and HASHDIFF on the stitched row (stitch_policy_tax_breakup_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_policy_tax_breakup_mt'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CESS_AMOUNT'
      - 'CGST_AMOUNT'
      - 'GST_BIFURCATION'
      - 'GST_TDS_AMOUNT'
      - 'GST_TYPE'
      - 'IGST_AMOUNT'
      - 'SGST_AMOUNT'
      - 'STAMP_DUTY_AMOUNT'
      - 'STAMP_DUTY_RECEIPT_NUMBER'
      - 'TOTAL_TAX_AMOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
