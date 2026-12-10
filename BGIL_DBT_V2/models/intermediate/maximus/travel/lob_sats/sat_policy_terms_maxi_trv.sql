{{ config(materialized='incremental') }}
-- AutomateDV sat for POLICY_TERMS_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__policy_terms'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'GEOGRAPHICAL_SCOPE'
  - 'CUSTOMISED_PRODUCT_INDICATOR'
  - 'EXCLUDED_COUNTRIES_DESCRIPTION'
  - 'EXCLUDED_COUNTRIES_REMARKS'
  - 'EXCLUDED_EVENTS_DESCRIPTION'
  - 'EXCLUDED_EVENTS_REMARKS'
  - 'MANDATORY_QUESTIONNAIRE_INDICATOR'
  - 'UNDERWRITING_RULES_BYPASSED_INDICATOR'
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
