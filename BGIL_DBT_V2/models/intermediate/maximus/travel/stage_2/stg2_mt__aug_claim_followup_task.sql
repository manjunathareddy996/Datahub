{{ config(materialized='view') }}
-- stg2 for AUG_CLAIM_FOLLOWUP_TASK_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_EVENT_FOLLOWUP), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes CLAIM_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
-- CLAIM key = FOREIGN_KEY, which is the claim number itself (= CLM_CLMD.CLAIMNO), so the old resolver
-- (left join to stg_mt__clm_clmd on foreign_key for w0_claimno, key = coalesce(w0_claimno, foreign_key)) is dropped.
{%- set yaml_metadata -%}
source_model: 'stg_mt__clm_clmd_claim_event_followup'
hashed_columns:
  CLAIM_HKEY: 'CLAIM_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ASSIGNED_TO_REFERENCE'
      - 'CREATED_BY_REFERENCE'
      - 'CREATED_DATE'
      - 'EVENT_EFFECTIVE_DATE'
      - 'FOLLOWUP_DESCRIPTION'
      - 'FOLLOWUP_EVENT_CODE'
      - 'FOLLOWUP_STATUS'
      - 'FOLLOWUP_TIMESTAMP'
      - 'JOB_STATUS'
      - 'KEYWORD'
      - 'LAST_UPDATED_BY_REFERENCE'
      - 'LAST_UPDATED_DATE'
      - 'PRIORITY_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),'')"
  CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when nullif(trim(foreign_key),'') is not null then nullif(trim(foreign_key), '') end),''))"
  ASSIGNED_TO_REFERENCE: "assigned_personal"
  CREATED_BY_REFERENCE: "created_by"
  CREATED_DATE: "created_date::timestamp_ntz"
  EVENT_EFFECTIVE_DATE: "event_effective_date::timestamp_ntz"
  FOLLOWUP_DESCRIPTION: "description_remarks"
  FOLLOWUP_EVENT_CODE: "event_code"
  FOLLOWUP_STATUS: "claim_followup_status"
  FOLLOWUP_TIMESTAMP: "followup_timestamp"
  JOB_STATUS: "job_status"
  KEYWORD: "keyword"
  LAST_UPDATED_BY_REFERENCE: "last_updated_by"
  LAST_UPDATED_DATE: "last_updated_date::timestamp_ntz"
  PRIORITY_INDICATOR: "priority_indicator"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_EVENT_FOLLOWUP'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
