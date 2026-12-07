{{ config(materialized='incremental') }}

-- TRAVEL STANDARD-MODEL sat() for SAT_PARTY_EMPLOYMENT (parent HUB_PARTY).

-- MERGED: includes the former SAT_AUG_PARTY_EMPLOYMENT columns (EMPLOYEE_NUMBER).
{%- set yaml_metadata -%}
source_model:
  - 'stg2_party_employment_bjaz_trv_loader_data_payer'
  - 'stg2_party_employment_bjaz_trv_loader_log_table_payer'
  - 'stg2_party_employment_ba_trv_data_policy_dtls_cft_emp_no'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'DESIGNATION'
  - 'EMPLOYMENT_STATUS'
  - 'EMPLOYEE_NUMBER'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_record_source_map:
  stg2_party_employment_bjaz_trv_loader_data_payer: 'OPUS_TRAVEL'
  stg2_party_employment_bjaz_trv_loader_log_table_payer: 'OPUS_TRAVEL'
  stg2_party_employment_ba_trv_data_policy_dtls_cft_emp_no: 'OPUS_TRAVEL'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map']) }}
