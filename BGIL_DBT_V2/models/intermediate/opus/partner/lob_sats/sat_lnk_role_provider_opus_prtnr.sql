{{ config(materialized='incremental') }}
-- AutomateDV sat for LNK_ROLE_PROVIDER_OPUS_PRTNR (Opus Partner). Loads this LOB's stg2 (on its intermediate stitch) only; nothing is merged with other LOBs here.
{%- set yaml_metadata -%}
source_model: 'stg2_op__lnk_role_provider'
src_pk: 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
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
