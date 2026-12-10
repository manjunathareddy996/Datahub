{{ config(materialized='incremental') }}
-- LNK_CLAIM_PARTY: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_claim_party feeds): opus_partner (1), maximus_travel (10).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (CLAIM | PARTY). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__clm_interested_parties__claim_party'
  - 'stg2_mt_lnk__clm_clmd_clmap_pv__claim_party'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim_party'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim_party_2'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim_party_3'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim_party_4'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_rska_msp_msd_prop_pv__claim_party_5'
  - 'stg2_mt_lnk__clm_clmd_clmpay__claim_party'
  - 'stg2_mt_lnk__clm_clmd_claim_reserve__claim_party'
  - 'stg2_mt_lnk__clm_clmd_clmpty__claim_party'
  - 'stg2_mt_lnk__clm_clmd_clmrsk_party__claim_party'
src_pk: 'CLAIM_PARTY_HKEY'
src_fk:
  - 'CLAIM_HKEY'
  - 'PARTY_HKEY'
src_extra_columns:
  - 'DBT_RUN_TS'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.link(src_pk=metadata_dict['src_pk'],
                     src_fk=metadata_dict['src_fk'],
                     src_extra_columns=metadata_dict['src_extra_columns'],
                     src_ldts=metadata_dict['src_ldts'],
                     src_source=metadata_dict['src_source'],
                     source_model=metadata_dict['source_model']) }}
