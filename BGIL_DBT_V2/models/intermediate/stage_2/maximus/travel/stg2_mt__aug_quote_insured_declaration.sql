{{ config(materialized='view') }}
-- stg2 for AUG_QUOTE_INSURED_DECLARATION_MT: single source (NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW), so no stitch. stg1 -> stg2 -> lob sat.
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
      - 'AGE_BAND'
      - 'CURRENT_MEDICATION_DETAIL'
      - 'DATE_OF_BIRTH'
      - 'PRE_EXISTING_DISEASE_CODE'
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')"
  QUOTE_NK: "'HUB_QUOTE|' || (nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),''))"
  AGE_BAND: "age_group"
  CURRENT_MEDICATION_DETAIL: "current_medication"
  DATE_OF_BIRTH: "date_of_birth::timestamp_ntz"
  PRE_EXISTING_DISEASE_CODE: "disease"
  PRE_EXISTING_DISEASE_DESCRIPTION: "disease_description"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
