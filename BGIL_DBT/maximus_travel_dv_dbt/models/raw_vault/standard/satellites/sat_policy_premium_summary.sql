{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat_multi_source() for SAT_POLICY_PREMIUM_SUMMARY.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, POLICY_HKEY, single-active.

-- Source: satfeed_mt_sat_policy_premium_summary (stitch_incremental over 5 feeder stg2s, one row per POLICY_HKEY);
-- converted automate_dv.sat -> sat_multi_source.
{%- set yaml_metadata -%}
source_model:
  - 'satfeed_mt_sat_policy_premium_summary'
src_pk: 'POLICY_HKEY'
src_payload:
  - 'BASE_PREMIUM'
  - 'GROSS_PREMIUM'
  - 'LOADING_AMOUNT'
  - 'NET_PREMIUM'
  - 'PREMIUM_OUTSTANDING'
  - 'REFUND_AMOUNT'
  - 'TOTAL_PREMIUM_COLLECTED'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
src_extra_columns:
  - 'DBT_RUN_TS'
src_record_source_map:
  satfeed_mt_sat_policy_premium_summary: 'MAXIMUS_TRAVEL'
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
                        'satfeed_mt_sat_policy_premium_summary': ['BASE_PREMIUM', 'GROSS_PREMIUM', 'LOADING_AMOUNT', 'NET_PREMIUM', 'PREMIUM_OUTSTANDING', 'REFUND_AMOUNT', 'TOTAL_PREMIUM_COLLECTED']
                    }) }}
