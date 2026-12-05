{{ config(materialized='incremental') }}
-- MAXIMUS TRAVEL sat() for SAT_COMMON_COMMUNICATION_PREFERENCE.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, PARTY_HKEY, single-active.
-- Source: satfeed_mt_sat_common_communication_preference, which now STITCHES the 4 feeders
-- (stitch_incremental) into one row per PARTY_HKEY instead of a UNION ALL; converted automate_dv.sat -> sat_multi_source.
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mt_sat_common_communication_preference'
src_pk: 'PARTY_HKEY'
src_payload:
  - 'GO_GREEN_OPT_IN_INDICATOR'
  - 'PREFERRED_CHANNEL_CODE'
  - 'PREFERRED_LANGUAGE_CODE'
  - 'SMS_OPT_IN_INDICATOR'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mt_sat_common_communication_preference: 'MAXIMUS_TRAVEL'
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
                        'satfeed_mt_sat_common_communication_preference': ['GO_GREEN_OPT_IN_INDICATOR', 'PREFERRED_CHANNEL_CODE', 'PREFERRED_LANGUAGE_CODE', 'SMS_OPT_IN_INDICATOR']
                    }) }}
