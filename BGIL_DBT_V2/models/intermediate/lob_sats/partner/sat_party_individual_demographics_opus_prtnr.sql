{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_INDIVIDUAL_DEMOGRAPHICS_OPUS_PRTNR (Opus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_op__party_individual_demographics'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ANNUAL_HOUSEHOLD_INCOME'
  - 'ANNUAL_INCOME'
  - 'DESIGNATION'
  - 'EDUCATIONAL_QUALIFICATION'
  - 'FATHER_NAME'
  - 'MARITAL_STATUS'
  - 'NUMBER_OF_CHILDREN'
  - 'OCCUPATIONCODE'
  - 'OCCUPATION_DESCRIPTION'
  - 'SPOUSE_NAME'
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
