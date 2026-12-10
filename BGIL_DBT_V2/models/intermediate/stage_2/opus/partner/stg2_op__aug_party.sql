{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_OP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_aug_party_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_party_op'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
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
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
