{{ config(materialized='view') }}
-- stg2 for AUG_LAWYER_ADVOCATE_ROLE_OP: single source (BJAZ_CLM_SUPP_EXTN), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_clm_supp_extn'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'BAR_ASSOCIATION_NAME'
      - 'ENROLMENT_NO'
      - 'COVERED_COURT_LOC'
      - 'LAWYER_TYPE'
      - 'DATE_OF_JOINING'
      - 'YR_EXPERIENCE'
      - 'NO_OF_BRIEFS'
      - 'NO_OF_CONSUMER'
      - 'NO_OF_JUNIOR'
      - 'NO_OF_WC'
      - 'NO_OF_MACT'
      - 'NO_OF_COMPANIES'
      - 'ACD_QUALIFICATION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "partner_id"
  PARTY_NK: "'HUB_PARTY|' || (partner_id)"
  BAR_ASSOCIATION_NAME: "bar_association_name"
  ENROLMENT_NO: "enrolment_no"
  COVERED_COURT_LOC: "covered_court_loc"
  LAWYER_TYPE: "lawyer_type"
  DATE_OF_JOINING: "date_of_joining"
  YR_EXPERIENCE: "yr_experience"
  NO_OF_BRIEFS: "no_of_briefs"
  NO_OF_CONSUMER: "no_of_consumer"
  NO_OF_JUNIOR: "no_of_junior"
  NO_OF_WC: "no_of_wc"
  NO_OF_MACT: "no_of_mact"
  NO_OF_COMPANIES: "no_of_companies"
  ACD_QUALIFICATION: "acd_qualification"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_CLM_SUPP_EXTN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
