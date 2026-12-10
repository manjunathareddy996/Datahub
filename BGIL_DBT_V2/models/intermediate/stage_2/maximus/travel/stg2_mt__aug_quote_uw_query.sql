{{ config(materialized='view') }}
-- stg2 for AUG_QUOTE_UW_QUERY_MT: single source (NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes QUOTE_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_qpd_polp_msp_imsd_inp_pv'
hashed_columns:
  QUOTE_HKEY: 'QUOTE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'QUERY_CODE'
      - 'QUERY_DESCRIPTION'
      - 'QUERY_REPLY_TEXT'
      - 'QUERY_STATUS'
      - 'QUERY_TYPE'
      - 'RAISED_BY_ROLE'
      - 'RAISED_BY_USER_REFERENCE'
      - 'REPLIED_BY_ROLE'
      - 'REPLIED_BY_USER_REFERENCE'
      - 'REPLY_DATE_TIME'
      - 'SERVICE_REQUEST_NUMBER'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  QUERY_CODE: "query_code"
  QUERY_DESCRIPTION: "query_details"
  QUERY_REPLY_TEXT: "query_reply"
  QUERY_STATUS: "query_status"
  QUERY_TYPE: "query_type"
  RAISED_BY_ROLE: "raised_by_role"
  RAISED_BY_USER_REFERENCE: "raised_byuser"
  REPLIED_BY_ROLE: "replied_by_role"
  REPLIED_BY_USER_REFERENCE: "replied_by_user"
  REPLY_DATE_TIME: "reply_date_and_time::timestamp_ntz"
  SERVICE_REQUEST_NUMBER: "sr_number"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
