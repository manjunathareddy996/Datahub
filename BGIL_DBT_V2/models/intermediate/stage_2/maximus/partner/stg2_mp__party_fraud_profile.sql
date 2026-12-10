{{ config(materialized='view') }}
-- stg2 for PARTY_FRAUD_PROFILE_MP: hashes PARTY_HKEY and HASHDIFF on the stitched row (stitch_party_fraud_profile_mp).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{%- set yaml_metadata -%}
source_model: 'stitch_party_fraud_profile_mp'
hashed_columns:
  PARTY_HKEY: 'PARTY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'FRAUD_SUSPICION_INDICATOR'
      - 'NEGATIVE_LIST_INDICATOR'
      - 'NEGATIVE_LIST_REASON'
      - 'WATCHENDDATE'
      - 'WATCH_START_DATE'
      - 'BLACKLISTDATE'
      - 'FRAUDSUSPICIONENDDATE'
      - 'FRAUD_SUSPICION_REASON'
      - 'FRAUDSUSPICIONSTARTDATE'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARTY_NK: "'HUB_PARTY|' || PARENT_BK"
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
