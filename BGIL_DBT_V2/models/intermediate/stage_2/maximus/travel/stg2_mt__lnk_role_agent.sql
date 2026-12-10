{{ config(materialized='view') }}
-- stg2 for LNK_ROLE_AGENT_MT: single source (NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_prp_pp_sp_pv'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AGENT_CODE'
      - 'IRDAI_AGENT_LICENCE_NUMBER'
      - 'IRDA_LISTED_PRIMARY_PROFESSION'
      - 'LICENCE_CATEGORY'
      - 'LICENCE_DETAILS_DESCRIPTION'
      - 'LICENCE_EXPIRY_DATE'
      - 'LICENCE_ISSUE_DATE'
      - 'SPECIAL_TDS_RATE'
      - 'SPECIAL_TDS_RATE_APPLICABLE_INDICATOR'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')"
  PARTY_NK: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  AGENT_CODE: "irda_code"
  IRDAI_AGENT_LICENCE_NUMBER: "license_number"
  LICENCE_CATEGORY: "license_type"
  LICENCE_EXPIRY_DATE: "license_expiry_date::timestamp_ntz"
  LICENCE_ISSUE_DATE: "license_issue_date::timestamp_ntz"
  SPECIAL_TDS_RATE: "special_rate"
  IRDA_LISTED_PRIMARY_PROFESSION: "irda_list_primary_profession"
  LICENCE_DETAILS_DESCRIPTION: "license_details"
  SPECIAL_TDS_RATE_APPLICABLE_INDICATOR: "special_rate_applicable"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
