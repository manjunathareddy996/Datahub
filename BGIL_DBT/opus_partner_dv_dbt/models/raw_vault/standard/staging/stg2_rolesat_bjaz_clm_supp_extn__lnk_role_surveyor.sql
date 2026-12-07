{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns SUR_LICENCE_EXP_DATE, IIISLA_MEM_NO, IIISLA_MEM_STATUS, HAS_IRDA_LICENCE_INDICATOR (was stg2_aug_rolesat_bjaz_clm_supp_extn__lnk_role_surveyor).

-- PARTNER STANDARD-MODEL per-table stage() for SAT_LNK_ROLE_SURVEYOR, table 'BJAZ_CLM_SUPP_EXTN'.
-- role-special: built directly off HUB_PARTY with a literal role_type_ck
-- ('surveyor') -- same modelling deviation ratified for Health (M3): a
-- load-time provenance label, not a fabricated business key.
-- BUG FIX (mapper feedback round 2): IRDAI_SURVEYOR_LICENCE_NUMBER was previously sourced from
-- 'irda_license', which sample data shows is a Y/N flag (["Y","N"]), not a licence number. The
-- real licence value lives in 'surveyor_license_no' (format "IRDA/IND/SLA-nnnnn", far higher
-- population). Re-pointed here; 'irda_license' itself has no canonical home (see mapper note).

{%- set yaml_metadata -%}
source_model: 'stg_partner__bjaz_clm_supp_extn'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'IRDAI_SURVEYOR_LICENCE_NUMBER'
      - 'LICENCE_CATEGORY'
      - 'SUR_LICENCE_EXP_DATE'
      - 'IIISLA_MEM_NO'
      - 'IIISLA_MEM_STATUS'
      - 'HAS_IRDA_LICENCE_INDICATOR'
derived_columns:
  PARENT_BK: 'partner_id'
  PARENT_NK: "'HUB_PARTY|' || (partner_id)"
  ROLE_TYPE_CK: '!surveyor'
  IRDAI_SURVEYOR_LICENCE_NUMBER: 'surveyor_license_no'
  LICENCE_CATEGORY: 'surveyor_category'
  SUR_LICENCE_EXP_DATE: 'sur_license_exp_date'
  IIISLA_MEM_NO: 'iiisla_mem_no'
  IIISLA_MEM_STATUS: 'iiisla_mem_status'
  HAS_IRDA_LICENCE_INDICATOR: 'irda_license'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_BJAZ_CLM_SUPP_EXTN'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
