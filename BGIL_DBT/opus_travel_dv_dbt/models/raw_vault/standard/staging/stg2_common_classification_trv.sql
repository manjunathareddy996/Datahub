{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL stage() pass for stitch_common_classification_trv -- serves SAT_COMMON_CLASSIFICATION.
-- PARTY_HKEY hashed once here (namespaced: 'HUB_PARTY|' || raw key), same formula as the former
-- per-table stg2s and the HUB_PARTY feeds, so keys are unchanged.
{%- set yaml_metadata -%}
source_model: 'stitch_common_classification_trv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CATEGORY_CODE'
derived_columns:
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
