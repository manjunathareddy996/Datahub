{{ config(materialized='view') }}
-- stg2 for AUG_DOCUMENT_DISPATCH_MT: single source (NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes DOCUMENT_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__clm_clmd_clmcov_msd_prop_pv'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'COURIER_NAME'
      - 'INWARD_DATE'
      - 'PROOF_OF_DELIVERY_NUMBER'
      - 'SENDER_NAME'
      - 'SPECIAL_ENCLOSURES_DESCRIPTION'
      - 'SPECIAL_ENCLOSURES_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),'')"
  DOCUMENT_NK: "'HUB_DOCUMENT|' || (nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),''))"
  COURIER_NAME: "courier_name"
  INWARD_DATE: "inward_date::timestamp_ntz"
  PROOF_OF_DELIVERY_NUMBER: "pod_number"
  SENDER_NAME: "sender_name"
  SPECIAL_ENCLOSURES_DESCRIPTION: "special_enclosures_details"
  SPECIAL_ENCLOSURES_INDICATOR: "special_enclosures_flag"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
