{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns CONTACT_PERSON_NAME, CONTACT_PERSON_DESIGNATION, NETWORK_TYPE, EMPANEL_DATE, DIAGNO_YN, PRIORITY_FLG, HOSP_SPEC_TYPE (was stg2_aug_rolesat_bjaz_hm_hospital_master__lnk_role_provider).

-- PARTNER STANDARD-MODEL per-table stage() for SAT_LNK_ROLE_PROVIDER, table 'BJAZ_HM_HOSPITAL_MASTER'.
-- role-special: built directly off HUB_PARTY with a literal role_type_ck
-- ('provider') -- same modelling deviation ratified for Health (M3): a
-- load-time provenance label, not a fabricated business key.

{%- set yaml_metadata -%}
source_model: 'stg_partner__bjaz_hm_hospital_master'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'EMPANELMENT_DATE'
      - 'SPECIALISATION'
      - 'PROVIDER_TYPE'
      - 'NETWORK_INDICATOR'
      - 'PREFERRED_PROVIDER_INDICATOR'
      - 'CONTACT_PERSON_NAME'
      - 'CONTACT_PERSON_DESIGNATION'
      - 'NETWORK_TYPE'
      - 'EMPANEL_DATE'
      - 'DIAGNO_YN'
      - 'PRIORITY_FLG'
      - 'HOSP_SPEC_TYPE'
derived_columns:
  PARENT_BK: 'hosid'
  PARENT_NK: "'HUB_PARTY|' || (hosid)"
  ROLE_TYPE_CK: '!provider'
  EMPANELMENT_DATE: 'date_of_sup'
  SPECIALISATION: 'hosp_speciality'
  PROVIDER_TYPE: 'hosp_type'
  NETWORK_INDICATOR: 'hos_status'
  PREFERRED_PROVIDER_INDICATOR: 'preferred_flag'
  CONTACT_PERSON_NAME: 'contact_person'
  CONTACT_PERSON_DESIGNATION: 'designation'
  NETWORK_TYPE: 'network_type'
  EMPANEL_DATE: 'empanel_date'
  DIAGNO_YN: 'diagno_yn'
  PRIORITY_FLG: 'priority_flg'
  HOSP_SPEC_TYPE: 'hosp_spec_type'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_PARTNER_BJAZ_HM_HOSPITAL_MASTER'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
