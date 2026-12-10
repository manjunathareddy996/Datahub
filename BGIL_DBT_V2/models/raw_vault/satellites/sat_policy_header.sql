{{ config(materialized='incremental') }}
-- Merged SAT_POLICY_HEADER: one active row per POLICY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). POLICY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_policy_header, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_policy_header'
src_pk: 'POLICY_SYSTEM_HKEY'
src_extra_columns:
  - 'POLICY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'COVER_NOTE_DATE'
  - 'COVER_NOTE_REFERENCE'
  - 'CO_INSURANCE_INDICATOR'
  - 'CURRENCY_CODE'
  - 'FIRST_YEAR_INDICATOR'
  - 'ISSUE_DATE'
  - 'MASTER_POLICY_REFERENCE'
  - 'NUMBER_OF_LIVES_COVERED'
  - 'POLICYHOLDER_REFERENCE'
  - 'POLICY_CHANNEL_TYPE'
  - 'POLICY_NUMBER'
  - 'POLICY_REFERENCE_NUMBER'
  - 'POLICY_REMARKS'
  - 'POLICY_STATUS'
  - 'POLICY_SUB_STATUS'
  - 'POLICY_TERM'
  - 'POLICY_TYPE'
  - 'PREMIUM_FREQUENCY'
  - 'PREMIUM_PAYER_REFERENCE'
  - 'PRODUCT_REFERENCE'
  - 'RISK_END_TIME'
  - 'RISK_EXPIRY_DATE'
  - 'RISK_INCEPTION_DATE'
  - 'RISK_START_TIME'
  - 'RURAL_SECTOR_POLICY_INDICATOR'
  - 'SUM_INSURED_TOTAL'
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
