{{ config(materialized='view') }}
-- MERGED: also carries the augmented columns EMPLOYEE_NUMBER (was stg2_aug_party_employment_bjaz_trv_loader_log_table_empno).

-- TRAVEL STANDARD-MODEL per-table stage() for SAT_PARTY_EMPLOYMENT, table 'BJAZ_TRV_LOADER_LOG_TABLE' (payer anchor).

{%- set yaml_metadata -%}
source_model: 'stg_travel__bjaz_trv_loader_log_table'
hashed_columns:
  PARTY_HKEY: 'PARENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DESIGNATION'
      - 'EMPLOYMENT_STATUS'
      - 'EMPLOYEE_NUMBER'
derived_columns:
  PARENT_BK: 'premiumpayerid'
  PARENT_NK: "'HUB_PARTY|' || (premiumpayerid)"
  DESIGNATION: 'designation'
  EMPLOYMENT_STATUS: 'empstatus'
  EMPLOYEE_NUMBER: 'empno'
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS_TRAVEL_BJAZ_TRV_LOADER_LOG_TABLE'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
