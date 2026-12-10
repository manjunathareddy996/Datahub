{{ config(materialized='view') }}
-- stg2 for ASSESSMENT_HEADER_MT: single source (NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_TELE_VERIFICATION_DETAILS), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes ASSESSMENT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_pol_tele'
hashed_columns:
  ASSESSMENT_HKEY: 'ASSESSMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ASSESSMENT_END_TIME'
      - 'ASSESSMENT_START_TIME'
      - 'ASSESSMENT_STATUS'
      - 'REQUESTED_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(transaction_id),'') is not null then 'TELEVERIF:' || nullif(trim(transaction_id), '') end),'')"
  ASSESSMENT_NK: "'HUB_ASSESSMENT|' || (nullif(trim(case when nullif(trim(transaction_id),'') is not null then 'TELEVERIF:' || nullif(trim(transaction_id), '') end),''))"
  ASSESSMENT_STATUS: "tele_varification_status"
  REQUESTED_DATE: "tele_varification_initiated_date::timestamp_ntz"
  ASSESSMENT_END_TIME: "end_time"
  ASSESSMENT_START_TIME: "start_time"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_TELE_VERIFICATION_DETAILS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
