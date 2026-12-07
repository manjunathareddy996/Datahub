{{ config(materialized='incremental') }}

-- MAXIMUS TRAVEL sat() for SAT_CLAIM_SLA_TRACKING.
-- Writes the SAME physical table as the OPUS build travel_dv_dbt: separate projects,
-- separate pipelines, one shared vault. This model declares ONLY this project's own
-- sources and only the payload it populates -- it does not union the sibling's models.
--
-- The sibling does not build this satellite, so this build ESTABLISHES its contract
-- (BUILD_RULES 7.3): bare HASHDIFF, CLAIM_HKEY, single-active.

-- MERGED: includes the former SAT_AUG_CLAIM_SLA_TRACKING payload (CASE_MANAGEMENT_INDICATOR, LOSS_MANAGEMENT_CASE_STATUS, LOSS_MANAGEMENT_INTERIM_UPDATE).
{%- set yaml_metadata -%}
source_model: 'satfeed_mt_sat_claim_sla_tracking'
src_pk: 'CLAIM_HKEY'
src_payload:
  - 'LAST_ACTION_DATE'
  - 'CASE_MANAGEMENT_INDICATOR'
  - 'LOSS_MANAGEMENT_CASE_STATUS'
  - 'LOSS_MANAGEMENT_INTERIM_UPDATE'
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                      src_payload=metadata_dict['src_payload'],
                      src_hashdiff=metadata_dict['src_hashdiff'],
                      src_ldts=metadata_dict['src_ldts'],
                      src_source=metadata_dict['src_source'],
                      source_model=metadata_dict['source_model']) }}
