{{ config(materialized='view') }}
-- stg2 for PARTY_AML_SCREENING_OP: single source (BJAZ_T_CKYC_PERSONAL_DTLS), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes PARTY_HKEY and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stage_kyc__bjaz_t_ckyc_personal_dtls'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CRSREPORTABLEINDICATOR'
      - 'TAXRESIDENCYCOUNTRY'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "part_id"
  PARTY_NK: "'HUB_PARTY|' || (part_id)"
  CRSREPORTABLEINDICATOR: "juri_flag"
  TAXRESIDENCYCOUNTRY: "juri_resi"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!BJAZ_T_CKYC_PERSONAL_DTLS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
