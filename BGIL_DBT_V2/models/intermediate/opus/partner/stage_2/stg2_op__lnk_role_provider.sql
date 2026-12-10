{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_PROVIDER_OP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_lnk_role_provider_op).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_lnk_role_provider_op'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMPANELMENT_DATE'
      - 'EMPANELMENT_STATUS'
      - 'NETWORK_INDICATOR'
      - 'PREFERRED_PROVIDER_INDICATOR'
      - 'PROVIDER_TYPE'
      - 'RE_EMPANELMENT_DUE_DATE'
      - 'SPECIALISATION'
      - 'SUPPLIER_ID'
      - 'BAGIC_LOCATION'
      - 'CLAIM_NEAR_ME_FLAG'
      - 'CLASS'
      - 'COMP_TYPE'
      - 'CONTACT_PERSON_DESIGNATION'
      - 'CONTACT_PERSON_NAME'
      - 'CON_EXPERTISE'
      - 'COVERED_AREA'
      - 'DEALER_CODE'
      - 'DEDUCTIBLE_EXEMPT'
      - 'DIAGNO_YN'
      - 'EMPANEL_DATE'
      - 'EW_WHITE_GOODS_FLG'
      - 'EXP_LOB_ENGINEERING_FLG'
      - 'EXP_LOB_FIRE_FLG'
      - 'EXP_LOB_LOSS_PROFIT_FLG'
      - 'EXP_LOB_MARINE_HULL_FLG'
      - 'EXP_LOB_MARIN_CARGO_FLG'
      - 'EXP_LOB_MISCELL_FLG'
      - 'EXP_LOB_MOTOR_FLG'
      - 'EXP_LOB_WORKMAN_COMP_FLG'
      - 'GRADE'
      - 'HOSP_SPEC_TYPE'
      - 'INVOICE_PATTERN'
      - 'IRN_FLAG'
      - 'JW_FLAG'
      - 'JW_ID'
      - 'LVS_FLAG'
      - 'MOU_STATUS'
      - 'NETWORK_TYPE'
      - 'NO_TOWING_VEHICLE'
      - 'ON_DUTY_FLAG'
      - 'OPERATION_PLACE'
      - 'ORIGIN_COMP'
      - 'ORIGIN_CONT'
      - 'OTHER_BAGIC_BUSINESS'
      - 'OWNERSHIP_DEPT'
      - 'PRIORITY'
      - 'PRIORITY_FLG'
      - 'SPEC_REPAIRER'
      - 'SUPP_OWNERSHIP'
      - 'SUPP_SCOPE'
      - 'TOWING_VEHICLE'
      - 'WORKSHOP_CATEGORY'
      - 'WORKSHOP_CLASS'
      - 'WORKSHOP_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
