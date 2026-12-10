{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_LAWYER_ADVOCATE_ROLE_OPUS_PRTNR (Opus Partner). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_op__aug_lawyer_advocate_role'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'BAR_ASSOCIATION_NAME'
  - 'ENROLMENT_NO'
  - 'COVERED_COURT_LOC'
  - 'LAWYER_TYPE'
  - 'DATE_OF_JOINING'
  - 'YR_EXPERIENCE'
  - 'NO_OF_BRIEFS'
  - 'NO_OF_CONSUMER'
  - 'NO_OF_JUNIOR'
  - 'NO_OF_WC'
  - 'NO_OF_MACT'
  - 'NO_OF_COMPANIES'
  - 'ACD_QUALIFICATION'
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
