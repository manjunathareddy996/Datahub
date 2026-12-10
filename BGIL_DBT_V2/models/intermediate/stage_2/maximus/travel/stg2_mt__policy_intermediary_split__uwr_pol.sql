{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_INTERMEDIARY_SPLIT (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_intermediary_split; never coalesced. Multi-active key = INTERMEDIARY_REFERENCE.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_pol'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'INTERMEDIARY_REFERENCE'
      - 'COMMISSION_AMOUNT'
      - 'SUB_IMD_CODE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),''))"
  INTERMEDIARY_REFERENCE: "coalesce('AGENT:' || nullif(trim(agent_code), ''),'')"
  COMMISSION_AMOUNT: "commision"
  SUB_IMD_CODE: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
