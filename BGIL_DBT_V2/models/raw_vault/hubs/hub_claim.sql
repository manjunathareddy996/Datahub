{{ config(materialized='incremental') }}
-- HUB_CLAIM: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_claim feeds): opus_partner (2), maximus_travel (19).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__clm_bases__claim'
  - 'stg2_mt_hub__clm_clmd__claim'
  - 'stg2_mt_hub__clm_clmd_claim_event_followup__claim'
  - 'stg2_mt_hub__clm_clmd_claim_reserve__claim'
  - 'stg2_mt_hub__clm_clmd_claim_reserve__claim_v2'
  - 'stg2_mt_hub__clm_clmd_clma_msp_msd_prop_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__claim_linked_claim'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__sat_claim_note__claim'
  - 'stg2_mt_hub__clm_clmd_clmcov_msd_prop_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmpay__claim'
  - 'stg2_mt_hub__clm_clmd_clmpay_payp_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmpty__claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_party__claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__claim_linked_baggage_delay_claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__claim_linked_health_claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__claim_linked_trip_delay_claim'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__sat_claim_note__claim'
src_pk: 'CLAIM_HKEY'
src_nk: 'PARENT_BK'
src_extra_columns:
  - 'DBT_RUN_TS'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.hub(src_pk=metadata_dict['src_pk'],
                    src_nk=metadata_dict['src_nk'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
