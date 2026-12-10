{{ config(materialized='view') }}
-- stg2 for SAT_AUG_POLICY_DOCUMENT_DISPATCH (Maximus Travel), source NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DISPATCH_DETAILS: multi-active, so no stitch.
-- Unioned with the other sources in union_aug_policy_document_dispatch; never coalesced. Multi-active key = DISPATCH_SERIAL_NUMBER.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_disp'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DISPATCH_SERIAL_NUMBER'
      - 'COURIER_NAME'
      - 'DELIVERY_MODE'
      - 'DELIVERY_STATUS'
      - 'DISPATCHED_DOCUMENT_TYPE'
      - 'DISPATCH_DATE'
      - 'DISPATCH_DESTINATION_TYPE'
      - 'DISPATCH_PRIORITY'
      - 'DISPATCH_REMARKS'
      - 'PROOF_OF_DELIVERY_NUMBER'
      - 'RECIPIENT_NAME'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || (nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),''))"
  DISPATCH_SERIAL_NUMBER: "coalesce(nullif(trim(serial_no), ''),'')"
  COURIER_NAME: "courier_name"
  DELIVERY_MODE: "dispatch_mode"
  DELIVERY_STATUS: "dispatch_status"
  DISPATCHED_DOCUMENT_TYPE: "document_type"
  DISPATCH_DATE: "dispatch_date::timestamp_ntz"
  DISPATCH_DESTINATION_TYPE: "dispatch_destination"
  DISPATCH_PRIORITY: "priority"
  DISPATCH_REMARKS: "remarks"
  PROOF_OF_DELIVERY_NUMBER: "pod_number"
  RECIPIENT_NAME: "recipient_name"
  LOAD_DATETIME: "REC_REFRESH_AT"
  RECORD_SOURCE: '!NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DISPATCH_DETAILS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
