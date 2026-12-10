{{ config(materialized='incremental') }}
-- Merged SAT_AUG_PARTY: one active row per PARTY_HKEY per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). PARTY_HKEY is kept as an extra
-- column for joins to the parent. Loads stitch_aug_party, which coalesces within each system.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_party'
src_pk: 'PARTY_SYSTEM_HKEY'
src_extra_columns:
  - 'PARTY_HKEY'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
  - 'AADHAAR_PAN_LINK_FLAG'
  - 'BMI'
  - 'BMI_FLAG'
  - 'CAUSE_OF_DEATH'
  - 'DATE_OF_BIRTH_M'
  - 'ECS_MANDATE_STATUS'
  - 'EXISTING_CUSTOMER_INDICATOR'
  - 'HEIGHT_FEET'
  - 'HEIGHT_INCHES'
  - 'HNI_FLAG'
  - 'IMPS_ACTIVE_DATE'
  - 'IMPS_END_DATE'
  - 'IT_RETURN_2YR'
  - 'IT_STATUS'
  - 'MARRIAGE_ANNIVERSARY_DATE'
  - 'MONTHLY_SALARY'
  - 'NUMBER_OF_DAUGHTERS'
  - 'NUMBER_OF_SONS'
  - 'OTHER_OCC'
  - 'PAN_AADHAAR_LINKED'
  - 'PAN_ACK_DT'
  - 'PAN_APP_NO'
  - 'PAN_STATUS'
  - 'PARENT_ENTITY_REFERENCE'
  - 'PAYMENT_MODE'
  - 'PREGNANT_MONTHS'
  - 'PRIOR_CLAIM_REASON'
  - 'PROOF_OF_DEATH_TYPE'
  - 'SMOKE_CONSUMP'
  - 'TWO_YR_ITR_FLAG'
  - 'WEBSITE_URL'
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
