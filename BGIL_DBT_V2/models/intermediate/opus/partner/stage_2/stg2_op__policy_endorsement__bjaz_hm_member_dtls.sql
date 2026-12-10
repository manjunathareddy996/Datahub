{{ config(materialized='view') }}
-- stg2 for SAT_POLICY_ENDORSEMENT (Opus Partner), source BJAZ_HM_MEMBER_DTLS: multi-active, so no stitch.
-- Unioned with the other sources in union_policy_endorsement; never coalesced. Multi-active key = ENDORSEMENT_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_hm_member_dtls'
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
  POLICY_NK: "'HUB_POLICY|' || (contract_id)"
  ENDORSEMENT_NUMBER: "endorsement_no"
  EFFECTIVE_DATE: "cast(null as varchar)"
  ENDORSEMENT_APPROVAL_DATE: "cast(null as varchar)"
  ENDORSEMENT_INVOICE_REFERENCE: "cast(null as varchar)"
  ENDORSEMENT_REASON: "cast(null as varchar)"
  ENDORSEMENT_REMARKS: "cast(null as varchar)"
  ENDORSEMENT_TYPE: "cast(null as varchar)"
  ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE: "cast(null as varchar)"
  PREMIUM_IMPACT_AMOUNT: "cast(null as varchar)"
  REVISED_SUM_INSURED_AMOUNT: "cast(null as varchar)"
  SUM_INSURED_IMPACT_AMOUNT: "cast(null as varchar)"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_HM_MEMBER_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
