{{ config(materialized='view') }}
-- stg2 for AUG_AFFINITY_MEMBERSHIP_OP: single source (AZBJ_PARTNER_EXTN), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stg_op__azbj_partner_extn'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'AA_MEMBERSHIP_NUMBER'
      - 'AA_MEMBERSHIP_EXPIRY_DATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "part_id"
  PARTY_NK: "'HUB_PARTY|' || (part_id)"
  AA_MEMBERSHIP_NUMBER: "aa_membership_number"
  AA_MEMBERSHIP_EXPIRY_DATE: "aa_membership_expiry_date"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!AZBJ_PARTNER_EXTN'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
