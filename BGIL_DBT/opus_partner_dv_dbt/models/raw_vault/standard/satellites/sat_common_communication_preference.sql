{{
    config(
        materialized='incremental',
        incremental_strategy='append',
    )
}}

-- PARTNER STANDARD-MODEL sat() for SAT_COMMON_COMMUNICATION_PREFERENCE (HUB_PARTY grain) -- stitch-backed, 2 table(s).
-- Source: stg2_shared__common_communication_preference_party_employment.
-- Shared table (OPUS + MAXIMUS partner): uses custom sat_multi_source instead of automate_dv.sat.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_shared__common_communication_preference_party_employment'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'CORRESPONDENCE_LANGUAGE'
  - 'MARKETINGOPTININDICATOR'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  stg2_shared__common_communication_preference_party_employment: 'OPUS_PARTNER'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ sat_multi_source(src_pk=metadata_dict['src_pk'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model'],
                    src_record_source_map=metadata_dict['src_record_source_map'],
                    src_column_map={
                        'stg2_shared__common_communication_preference_party_employment': ['CORRESPONDENCE_LANGUAGE', 'MARKETINGOPTININDICATOR']
                    }) }}
