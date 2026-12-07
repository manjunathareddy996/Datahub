{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER STANDARD-MODEL sat_multi_source() for SAT_LNK_ROLE_PROVIDER (HUB_PARTY grain, role-special: 'provider').

-- MERGED: includes the former SAT_AUG_LNK_ROLE_PROVIDER columns (BAGIC_LOCATION, CLAIM_NEAR_ME_FLAG, CLASS, COMP_TYPE, CONTACT_PERSON_DESIGNATION, CONTACT_PERSON_NAME, CON_EXPERTISE, COVERED_AREA, DEALER_CODE, DEDUCTIBLE_EXEMPT, DIAGNO_YN, EMPANEL_DATE, EW_WHITE_GOODS_FLG, EXP_LOB_ENGINEERING_FLG, EXP_LOB_FIRE_FLG, EXP_LOB_LOSS_PROFIT_FLG, EXP_LOB_MARINE_HULL_FLG, EXP_LOB_MARIN_CARGO_FLG, EXP_LOB_MISCELL_FLG, EXP_LOB_MOTOR_FLG, EXP_LOB_WORKMAN_COMP_FLG, GRADE, HOSP_SPEC_TYPE, INVOICE_PATTERN, IRN_FLAG, JW_FLAG, JW_ID, LVS_FLAG, MOU_STATUS, NETWORK_TYPE, NO_TOWING_VEHICLE, ON_DUTY_FLAG, OPERATION_PLACE, ORIGIN_COMP, ORIGIN_CONT, OTHER_BAGIC_BUSINESS, OWNERSHIP_DEPT, PRIORITY, PRIORITY_FLG, SPEC_REPAIRER, SUPP_OWNERSHIP, SUPP_SCOPE, TOWING_VEHICLE, WORKSHOP_CATEGORY, WORKSHOP_CLASS, WORKSHOP_NAME).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_rolesat_bjaz_hm_hospital_master__lnk_role_provider'
  - 'stg2_rolesat_clm_suppliers__lnk_role_provider'
  - 'stg2_rolesat_bjaz_clm_supp_extn__lnk_role_provider'
src_pk: 'PARTY_HKEY'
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
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_rolesat_bjaz_hm_hospital_master__lnk_role_provider: 'OPUS_PARTNER'
  stg2_rolesat_clm_suppliers__lnk_role_provider: 'OPUS_PARTNER'
  stg2_rolesat_bjaz_clm_supp_extn__lnk_role_provider: 'OPUS_PARTNER'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_rolesat_bjaz_hm_hospital_master__lnk_role_provider': ['EMPANELMENT_DATE', 'SPECIALISATION', 'PROVIDER_TYPE', 'NETWORK_INDICATOR', 'PREFERRED_PROVIDER_INDICATOR', 'CONTACT_PERSON_NAME', 'CONTACT_PERSON_DESIGNATION', 'NETWORK_TYPE', 'EMPANEL_DATE', 'DIAGNO_YN', 'PRIORITY_FLG', 'HOSP_SPEC_TYPE'],
                        'stg2_rolesat_clm_suppliers__lnk_role_provider': ['EMPANELMENT_DATE', 'RE_EMPANELMENT_DUE_DATE', 'EMPANELMENT_STATUS', 'PROVIDER_TYPE', 'SUPPLIER_ID'],
                        'stg2_rolesat_bjaz_clm_supp_extn__lnk_role_provider': ['GRADE', 'CLASS', 'DEALER_CODE', 'MOU_STATUS', 'TOWING_VEHICLE', 'NO_TOWING_VEHICLE', 'COVERED_AREA', 'WORKSHOP_CATEGORY', 'CONTACT_PERSON_NAME', 'SPEC_REPAIRER', 'ORIGIN_COMP', 'COMP_TYPE', 'ORIGIN_CONT', 'CON_EXPERTISE', 'OPERATION_PLACE', 'OTHER_BAGIC_BUSINESS', 'BAGIC_LOCATION', 'WORKSHOP_NAME', 'WORKSHOP_CLASS', 'SUPP_OWNERSHIP', 'SUPP_SCOPE', 'PRIORITY', 'EW_WHITE_GOODS_FLG', 'EXP_LOB_FIRE_FLG', 'EXP_LOB_MARIN_CARGO_FLG', 'EXP_LOB_MOTOR_FLG', 'EXP_LOB_MISCELL_FLG', 'EXP_LOB_MARINE_HULL_FLG', 'EXP_LOB_ENGINEERING_FLG', 'EXP_LOB_LOSS_PROFIT_FLG', 'EXP_LOB_WORKMAN_COMP_FLG', 'LVS_FLAG', 'IRN_FLAG', 'OWNERSHIP_DEPT', 'INVOICE_PATTERN', 'DEDUCTIBLE_EXEMPT', 'ON_DUTY_FLAG', 'CLAIM_NEAR_ME_FLAG', 'JW_ID', 'JW_FLAG']
                    }) }}