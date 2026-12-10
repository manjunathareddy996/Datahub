{{ config(materialized='view') }}
-- stg2 for AUG_PARTY_CLAIM_HISTORY_MT: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_aug_party_claim_history_mt).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_aug_party_claim_history_mt'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'CLAIM_APPLICANT_DATE_OF_BIRTH'
      - 'CLAIM_APPLICANT_NAME'
      - 'CLAIM_APPLICANT_SALUTATION'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
