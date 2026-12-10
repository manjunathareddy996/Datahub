{{ config(materialized='incremental') }}
-- AutomateDV sat for POLICY_GROUP_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (directly on stg1, single source) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__policy_group'
src_pk: 'POLICY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CHILD_POLICY_PLAN_CODE'
  - 'EMPLOYER_ORGANISATION_NAME'
  - 'GLOBAL_ACCOUNT_INDICATOR'
  - 'GROUP_NAME'
  - 'GROUP_TYPE'
  - 'INSURED_EMPLOYEE_CODE'
  - 'PROGRAMME_IDENTIFIER'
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
