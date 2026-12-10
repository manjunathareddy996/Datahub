{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_SURVEYOR_OP: single source (BJAZ_CLM_SUPP_EXTN), so no stitch. stg1 -> stg2 -> lob sat.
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
      - 'IRDAI_SURVEYOR_LICENCE_NUMBER'
      - 'LICENCE_CATEGORY'
      - 'HAS_IRDA_LICENCE_INDICATOR'
      - 'IIISLA_MEM_NO'
      - 'IIISLA_MEM_STATUS'
      - 'SUR_LICENCE_EXP_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "partner_id"
  PARTY_NK: "'HUB_PARTY|' || (partner_id)"
  IRDAI_SURVEYOR_LICENCE_NUMBER: "surveyor_license_no"
  LICENCE_CATEGORY: "surveyor_category"
  HAS_IRDA_LICENCE_INDICATOR: "irda_license"
  IIISLA_MEM_NO: "iiisla_mem_no"
  IIISLA_MEM_STATUS: "iiisla_mem_status"
  SUR_LICENCE_EXP_DATE: "sur_license_exp_date"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_CLM_SUPP_EXTN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
