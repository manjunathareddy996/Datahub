{{ config(materialized='view') }}
-- stg2 for PROVIDER_TARIFF_OP: single source (BJAZ_HM_HOSPITAL_MASTER), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__bjaz_hm_hospital_master'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DISCOUNT_PERCENTAGE'
      - 'EFFECTIVE_DATE'
      - 'EXPIRY_DATE'
      - 'TARIFF_RATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "hosid"
  PARTY_NK: "'HUB_PARTY|' || (hosid)"
  DISCOUNT_PERCENTAGE: "imps_discnt_on"
  EFFECTIVE_DATE: "imps_tarif_frm"
  EXPIRY_DATE: "imps_tarif_to"
  TARIFF_RATE: "imps_payment_lmt"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_HM_HOSPITAL_MASTER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
