{{ config(materialized='view') }}
-- stg2 for CLAIM_HEALTH_DETAIL_MT: hashes CLAIM_HKEY and HASHDIFF on the stitched row (stitch_claim_health_detail_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_health_detail_mt'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  CLAIM_NK: "'HUB_CLAIM|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
