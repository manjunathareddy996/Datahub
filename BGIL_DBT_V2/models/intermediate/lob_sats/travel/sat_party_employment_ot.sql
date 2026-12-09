{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_EMPLOYMENT_OT (Opus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_ot__party_employment'
src_pk: 'PARTY_HKEY'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'DESIGNATION'
  - 'EMPLOYMENT_STATUS'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
