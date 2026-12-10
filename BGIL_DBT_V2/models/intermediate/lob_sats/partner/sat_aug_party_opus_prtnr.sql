{{ config(materialized='incremental') }}
-- AutomateDV sat for AUG_PARTY_OPUS_PRTNR (Opus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_op__aug_party'
src_pk: 'PARTY_HKEY'
src_extra_columns:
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
