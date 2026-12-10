{{ config(materialized='incremental') }}
-- Merged SAT_CLAIM_HEALTH_DETAIL: one active row per CLAIM_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). CLAIM_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_claim_health_detail, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_claim_health_detail'
src_pk: 'CLAIM_SYSTEM_HKEY'
src_extra_columns:
  - 'CLAIM_HKEY'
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
src_source: 'SOURCE_SYSTEM'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
