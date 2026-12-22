{{ config(materialized='incremental') }}
-- HUB_POLICY: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs: opus_partner (1: OCP_POLICY_BASES, TOP_INDICATOR = 'Y' only), opus_travel (2), maximus_partner (1), maximus_travel (31).
-- The 27 old opus_partner legs were replaced by OCP_POLICY_BASES; their stg2 models are kept for the links / sats that use them.
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- Opus Travel: BA_TRV_DATA_POLICY_DTLS and BJAZ_TRV_RIDER_DTLS removed on request: they keyed the policy on
-- TRV_DATA_NO (internal record number, not a policy number). The loader data / log table sources carry the policy number.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__ocp_policy_bases__policy'
  - 'stg2_ot_hub__bjaz_trv_loader_data__policy'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__policy'
  - 'stg2_mp_hub__pd_prop_sp_pv__policy'
  - 'stg2_mt_hub__clm_clmd__policy'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__policy'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__policy_master_policy'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__policy'
  - 'stg2_mt_hub__uwr_pol__policy'
  - 'stg2_mt_hub__uwr_pol_disp__policy'
  - 'stg2_mt_hub__uwr_pol_endt__policy'
  - 'stg2_mt_hub__uwr_pol_ins_cov__policy'
  - 'stg2_mt_hub__uwr_pol_ins_cov_covp_sp_pv__policy'
  - 'stg2_mt_hub__uwr_pol_ins_cov_covp_sp_pv__sat_policy_premium_head__policy'
  - 'stg2_mt_hub__uwr_pol_ins_mbr__policy_insured_member'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_party_relation__policy_insured_member'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__policy'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__sat_policy_classification__policy'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__sat_policy_premium_head__policy'
  - 'stg2_mt_hub__uwr_pol_policy_relation__policy'
  - 'stg2_mt_hub__uwr_pol_polp_msp_msd_prop_pv__policy'
  - 'stg2_mt_hub__uwr_pol_polp_msp_msd_prop_pv__sat_policy_premium_head__policy'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__policy'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__policy_master_policy'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__policy_previous_policy'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__sat_policy_classification__policy'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__sat_policy_discount_loading_applied__policy'
  - 'stg2_mt_hub__uwr_pol_prevpol__policy_previous_policy'
  - 'stg2_mt_hub__uwr_pol_prp__policy_proposer'
  - 'stg2_mt_hub__uwr_pol_prp_party_relation__policy_proposer'
  - 'stg2_mt_hub__uwr_pol_wrk__policy'
  - 'stg2_mt_hub__uwr_prem__policy'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__policy_master_policy'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__policy_previous_policy'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__policy_previous_policy_portability'
src_pk: 'POLICY_HKEY'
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
