{{ config(materialized='view') }}
-- stg2 for LOSS_EVENT_DETAIL_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes LOSS_EVENT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmap_pv'
hashed_columns:
  LOSS_EVENT_HKEY: 'LOSS_EVENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'FIR_DATE'
      - 'LOSS_DESCRIPTION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when coalesce(nullif(trim(intimation_number),''), nullif(trim(claimno),'')) is not null then 'LOSSEVT:' || coalesce(nullif(trim(intimation_number), ''), nullif(trim(claimno), '')) end),'')"
  LOSS_EVENT_NK: "'HUB_LOSS_EVENT|' || (nullif(trim(case when coalesce(nullif(trim(intimation_number),''), nullif(trim(claimno),'')) is not null then 'LOSSEVT:' || coalesce(nullif(trim(intimation_number), ''), nullif(trim(claimno), '')) end),''))"
  FIR_DATE: "coalesce(police_reported_date, police_report_date)::timestamp_ntz"
  LOSS_DESCRIPTION: "coalesce(description_of_loss, loss_description)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
