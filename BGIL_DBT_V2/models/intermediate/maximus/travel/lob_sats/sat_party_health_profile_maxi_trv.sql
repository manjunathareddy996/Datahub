{{ config(materialized='incremental') }}
-- AutomateDV sat for PARTY_HEALTH_PROFILE_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__party_health_profile'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'CURRENT_MEDICATION_DETAIL'
  - 'DISABILITY_INDICATOR'
  - 'DISABILITY_PERCENTAGE'
  - 'HEIGHT'
  - 'PRE_EXISTING_DISEASE_DESCRIPTION'
  - 'WEIGHT'
  - 'DISABILITY_BODY_LOCATION'
  - 'ICD_DIAGNOSIS_CODE'
  - 'SURGERY_HISTORY_DESCRIPTION'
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
