{{ config(materialized='view') }}
-- stg2 for HUB_PAYMENT_INSTRUMENT: old leg stg2_mt__uwr_pol_policy_payment_information.PAYMENT_INSTRUMENT_HKEY
-- Key expression copied from the old build. A NULL business key hashes to NULL and automate_dv.hub drops it.
{%- set yaml_metadata -%}
source_model: 'stg_mt__uwr_pol_policy_payment_information'
hashed_columns:
  PAYMENT_INSTRUMENT_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(cheque_number),'') is not null then 'CHEQUE:' || nullif(trim(cheque_number), '') end),'')"
  PARENT_NK: "'HUB_PAYMENT_INSTRUMENT|' || (nullif(trim(case when nullif(trim(cheque_number),'') is not null then 'CHEQUE:' || nullif(trim(cheque_number), '') end),''))"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
