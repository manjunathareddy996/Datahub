{{ config(materialized='incremental') }}
-- HUB_POLICY: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_policy feeds): opus_partner (27), opus_travel (4), maximus_partner (1), maximus_travel (31).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__azbj_partner_extn__policy_via_policy_header'
  - 'stg2_op_hub__ba_hcp_dt_mem__policy'
  - 'stg2_op_hub__bjaz_ctngy_ff_dtls_extn__policy'
  - 'stg2_op_hub__bjaz_ctngy_gc_mem_data__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_ctngy_pa_mem_dtls__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_ec_mem_dtls_extn__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_hc_part_extn__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_hcf_member_dtls__policy'
  - 'stg2_op_hub__bjaz_hcf_member_dtls__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_hlt_ensure_mem_dtls__policy_via_policy_bonus_tracking'
  - 'stg2_op_hub__bjaz_hm_member_dtls__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_pa_detl_extn__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_sh_mem_dtls_extn__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_spp_member_dtls__policy'
  - 'stg2_op_hub__bjaz_spp_member_dtls__policy_via_policy_header'
  - 'stg2_op_hub__bjaz_starpkg_ff_dtls__policy'
  - 'stg2_op_hub__bjaz_t_ckyc_otp__policy'
  - 'stg2_op_hub__bjaz_t_ckyc_search__policy'
  - 'stg2_op_hub__bjaz_t_ekyc__policy'
  - 'stg2_op_hub__bjaz_t_kyc_auth__policy'
  - 'stg2_op_hub__bjaz_t_kyc_details__policy'
  - 'stg2_op_hub__bjaz_t_kyc_incoming__policy'
  - 'stg2_op_hub__bjaz_t_kyc_name_match__policy'
  - 'stg2_op_hub__bjaz_t_kyc_ocr__policy'
  - 'stg2_op_hub__bjaz_t_kyc_poa_document__policy'
  - 'stg2_op_hub__bjaz_t_kyc_poi_document__policy'
  - 'stg2_op_hub__ocp_interested_parties__policy'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__policy'
  - 'stg2_ot_hub__bjaz_trv_loader_data__policy'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__policy'
  - 'stg2_ot_hub__bjaz_trv_rider_dtls__policy'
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
