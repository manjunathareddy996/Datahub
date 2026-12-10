{{ config(materialized='view') }}
-- stg2 for PARTY_FRAUD_PROFILE_MP: single source (BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'FRAUD_SUSPICION_INDICATOR'
      - 'NEGATIVE_LIST_INDICATOR'
      - 'NEGATIVE_LIST_REASON'
      - 'WATCHENDDATE'
      - 'WATCH_START_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  FRAUD_SUSPICION_INDICATOR: "suspected_fraud"
  NEGATIVE_LIST_INDICATOR: "blacklisted"
  NEGATIVE_LIST_REASON: "blacklist_details"
  WATCHENDDATE: "(blacklisted_expiry_date)::timestamp_ntz"
  WATCH_START_DATE: "blacklisted_effective_date::timestamp_ntz"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
