{{ config(materialized='view') }}
-- stg2 for AUG_LNK_ROLE_PROVIDER_MT: single source (NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_ROLE_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_prp_pp_sp_pv'
hashed_columns:
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'NATIONAL_TIE_UP_INFORMATION'
      - 'TASK_ALLOCATION_THRESHOLD'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'')"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),''))"
  NATIONAL_TIE_UP_INFORMATION: "national_tieup_information"
  TASK_ALLOCATION_THRESHOLD: "task_threshold"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
