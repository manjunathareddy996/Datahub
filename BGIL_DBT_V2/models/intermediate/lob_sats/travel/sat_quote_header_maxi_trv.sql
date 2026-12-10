{{ config(materialized='incremental') }}
-- AutomateDV sat for QUOTE_HEADER_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__quote_header'
src_pk: 'QUOTE_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'LEAD_REFERENCE'
  - 'PROSPECT_REFERENCE'
  - 'QUOTE_REMARKS'
  - 'QUOTE_SOURCE'
  - 'QUOTE_STATUS'
  - 'REQUESTED_COVER_START_DATE'
  - 'REQUESTED_POLICY_TERM'
  - 'REQUESTED_SUM_INSURED'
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
