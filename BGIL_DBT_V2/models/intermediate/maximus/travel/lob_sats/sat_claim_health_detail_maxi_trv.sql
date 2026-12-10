{{ config(materialized='incremental') }}
-- AutomateDV sat for CLAIM_HEALTH_DETAIL_MAXI_TRV (Maximus Travel). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_mt__claim_health_detail'
src_pk: 'CLAIM_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'ADMISSION_DATE'
  - 'ADVERSE_MEDICAL_HISTORY_DESCRIPTION'
  - 'AILMENT_DESCRIPTION'
  - 'DISCHARGE_DATE'
  - 'DISEASE_CATEGORY'
  - 'HEALTH_CLAIM_REMARKS'
  - 'ICD_CODE'
  - 'ICD_DESCRIPTION'
  - 'LENGTH_OF_STAY'
  - 'MEDICALLY_ADMISSIBLE_INDICATOR'
  - 'PRE_EXISTING_DISEASE_DESCRIPTION'
  - 'PRE_EXISTING_DISEASE_RELATED_INDICATOR'
  - 'PRE_EXISTING_ILLNESS_DESCRIPTION'
  - 'SYSTEM_OF_MEDICINE'
  - 'TREATING_DOCTOR_NAME'
  - 'TREATMENT_TYPE'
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
