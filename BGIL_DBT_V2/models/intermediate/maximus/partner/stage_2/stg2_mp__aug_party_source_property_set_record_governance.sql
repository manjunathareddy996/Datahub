{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_SOURCE_PROPERTY_SET_RECORD_GOVERNANCE_MP: single source (pd_prop_msdp_pv), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mp__pd_prop_msdp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'APPROVEDREJECTEDBYREFERENCE'
      - 'APPROVEDREJECTEDDATE'
      - 'CHANGEEFFECTIVEFROMDATE'
      - 'PROPERTYEFFECTIVEDATE'
      - 'PROPERTYENDDATE'
      - 'PROPERTYEXPIRYDATE'
      - 'PROPERTYRECORDSTATUS'
      - 'PROPERTYSETREMARKS'
      - 'PROPERTYSTARTDATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "foreign_key"
  PARTY_NK: "'HUB_PARTY|' || (foreign_key)"
  APPROVEDREJECTEDBYREFERENCE: "approvedrejected_by"
  APPROVEDREJECTEDDATE: "(approvedrejected_date)::timestamp_ntz"
  CHANGEEFFECTIVEFROMDATE: "(with_effective_from)::timestamp_ntz"
  PROPERTYEFFECTIVEDATE: "(effective_date)::timestamp_ntz"
  PROPERTYENDDATE: "(end_date)::timestamp_ntz"
  PROPERTYEXPIRYDATE: "(expiry_date)::timestamp_ntz"
  PROPERTYRECORDSTATUS: "status"
  PROPERTYSETREMARKS: "remarks"
  PROPERTYSTARTDATE: "(start_date)::timestamp_ntz"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!pd_prop_msdp_pv'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
