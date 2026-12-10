{{ config(materialized='incremental') }}
-- AutomateDV sat for LNK_ROLE_SURVEYOR_OPUS_PRTNR (Opus Partner). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_op__lnk_role_surveyor'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'IRDAI_SURVEYOR_LICENCE_NUMBER'
  - 'LICENCE_CATEGORY'
  - 'HAS_IRDA_LICENCE_INDICATOR'
  - 'IIISLA_MEM_NO'
  - 'IIISLA_MEM_STATUS'
  - 'SUR_LICENCE_EXP_DATE'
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
