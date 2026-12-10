{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_CLAIM_DOCUMENT_REQUIREMENT_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__aug_claim_document_requirement'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'REQUIRED_FROM_ROLE'
  - 'REQUIREMENT_CLOSURE_DATE'
  - 'REQUIREMENT_REMARKS'
  - 'REQUIREMENT_RESPONSE'
  - 'REQUIREMENT_STATUS'
  - 'REQUIREMENT_TYPE_NAME'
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
