{{ config(materialized='incremental') }}
-- AutomateDV sat for POLICY_HEADER_OPUS_TRV (Opus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_ot__policy_header'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'COVER_NOTE_DATE'
  - 'COVER_NOTE_REFERENCE'
  - 'ISSUE_DATE'
  - 'MASTER_POLICY_REFERENCE'
  - 'NUMBER_OF_LIVES_COVERED'
  - 'POLICY_NUMBER'
  - 'POLICY_TYPE'
  - 'RISK_EXPIRY_DATE'
  - 'RISK_INCEPTION_DATE'
  - 'RURAL_SECTOR_POLICY_INDICATOR'
  - 'SUM_INSURED_TOTAL'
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
