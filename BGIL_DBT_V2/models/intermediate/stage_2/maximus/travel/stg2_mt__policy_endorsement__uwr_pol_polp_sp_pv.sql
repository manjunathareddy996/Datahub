{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_ENDORSEMENT (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_endorsement; never coalesced. Multi-active key = ENDORSEMENT_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_polp_sp_pv'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ENDORSEMENT_NUMBER'
      - 'EFFECTIVE_DATE'
      - 'ENDORSEMENT_APPROVAL_DATE'
      - 'ENDORSEMENT_INVOICE_REFERENCE'
      - 'ENDORSEMENT_REASON'
      - 'ENDORSEMENT_REMARKS'
      - 'ENDORSEMENT_TYPE'
      - 'ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE'
      - 'PREMIUM_IMPACT_AMOUNT'
      - 'REVISED_SUM_INSURED_AMOUNT'
      - 'SUM_INSURED_IMPACT_AMOUNT'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  ENDORSEMENT_NUMBER: "coalesce(nullif(trim(bagic_endorsement_number), ''),'')"
  EFFECTIVE_DATE: "cast(null as varchar)"
  ENDORSEMENT_APPROVAL_DATE: "cast(null as varchar)"
  ENDORSEMENT_INVOICE_REFERENCE: "endorsement_invoice"
  ENDORSEMENT_REASON: "reason_for_initiating_this_action"
  ENDORSEMENT_REMARKS: "cast(null as varchar)"
  ENDORSEMENT_TYPE: "type_of_endorsement"
  ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE: "unique_identification_code_for_endt"
  PREMIUM_IMPACT_AMOUNT: "cast(null as varchar)"
  REVISED_SUM_INSURED_AMOUNT: "cast(null as varchar)"
  SUM_INSURED_IMPACT_AMOUNT: "cast(null as varchar)"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
