{{ config(materialized='incremental') }}
-- HUB_LOCATION: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_location feeds): opus_partner (19), opus_travel (4), maximus_partner (3), maximus_travel (25).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__azbj_address_extn__location_via_common_address'
  - 'stg2_op_hub__azbj_partner_extn__location'
  - 'stg2_op_hub__bjaz_clm_supp_extn__location'
  - 'stg2_op_hub__bjaz_clm_supp_extn__location_via_common_address'
  - 'stg2_op_hub__bjaz_cp_address_link__location'
  - 'stg2_op_hub__bjaz_m_kyc_driving_licence__location_via_common_address'
  - 'stg2_op_hub__bjaz_m_kyc_gstn__location_via_common_address'
  - 'stg2_op_hub__bjaz_m_kyc_voter__location_via_common_address'
  - 'stg2_op_hub__bjaz_pincode__location_via_common_address'
  - 'stg2_op_hub__bjaz_pincode_master__location_via_common_address'
  - 'stg2_op_hub__bjaz_t_ckyc_personal_dtls__location_correspondence_via_common_address'
  - 'stg2_op_hub__bjaz_t_ckyc_personal_dtls__location_jurisdiction_via_common_address'
  - 'stg2_op_hub__bjaz_t_ckyc_personal_dtls__location_permanent_via_common_address'
  - 'stg2_op_hub__bjaz_t_ekyc__location_via_common_address'
  - 'stg2_op_hub__bjaz_t_kyc_ocr__location_via_common_address'
  - 'stg2_op_hub__clm_suppliers__location'
  - 'stg2_op_hub__cp_addresses__location_via_common_address'
  - 'stg2_op_hub__cp_partners__location'
  - 'stg2_op_hub__ocp_interested_parties__location'
  - 'stg2_ot_hub__bjaz_trv_loader_data__location_addr'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__location_addr'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__location_transitfrom'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__location_transitto'
  - 'stg2_mp_hub__pd_addr__location'
  - 'stg2_mp_hub__pd_party_addr_prop_pv__location'
  - 'stg2_mp_hub__pd_prop_sp_pv__location'
  - 'stg2_mt_hub__clm_clmd_clma_msp_msd_prop_pv__location_document_inward_origin_address'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_claim_correspondence_address'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_claim_loss_location'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_claim_reference_address'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_claimant_correspondence_address'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_customer_analytics_location'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_inspection_address'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_stored_country'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__location_stored_state'
  - 'stg2_mt_hub__clm_clmd_clmcov_msd_prop_pv__location'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__location_claim_expense_party_address'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__location_claim_loss_location'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__location_treating_hospital_address'
  - 'stg2_mt_hub__uwr_pol_disp__location'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pa__location_insured_member_address'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pa_address_prop_pv__location'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__location_correspondence_local'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__location_insured_member_permanent_overseas'
  - 'stg2_mt_hub__uwr_pol_off_oa__location_office_address'
  - 'stg2_mt_hub__uwr_pol_off_oa_address_prop_pv__location'
  - 'stg2_mt_hub__uwr_pol_prp_pa__location_proposer_address'
  - 'stg2_mt_hub__uwr_pol_prp_pa_address_prop_pv__location'
  - 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__location_correspondence_local'
  - 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__location_permanent_overseas'
  - 'stg2_mt_hub__uwr_qpd_rskl__location'
src_pk: 'LOCATION_HKEY'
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
