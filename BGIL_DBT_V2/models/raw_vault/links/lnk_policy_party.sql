{{ config(materialized='incremental') }}
-- LNK_POLICY_PARTY: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_policy_party feeds): opus_partner (14), opus_travel (4), maximus_partner (1), maximus_travel (5).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (POLICY | PARTY). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__azbj_partner_extn__policy_party'
  - 'stg2_op_lnk__ba_hcp_dt_mem__policy_party'
  - 'stg2_op_lnk__bjaz_ctngy_ff_dtls_extn__policy_party'
  - 'stg2_op_lnk__bjaz_ctngy_pa_mem_dtls__policy_party'
  - 'stg2_op_lnk__bjaz_ec_mem_dtls_extn__policy_party'
  - 'stg2_op_lnk__bjaz_hcf_member_dtls__policy_party'
  - 'stg2_op_lnk__bjaz_hc_part_extn__policy_party'
  - 'stg2_op_lnk__bjaz_hlt_ensure_mem_dtls__policy_party'
  - 'stg2_op_lnk__bjaz_hm_member_dtls__policy_party'
  - 'stg2_op_lnk__bjaz_pa_detl_extn__policy_party'
  - 'stg2_op_lnk__bjaz_sh_mem_dtls_extn__policy_party'
  - 'stg2_op_lnk__bjaz_spp_member_dtls__policy_party'
  - 'stg2_op_lnk__bjaz_starpkg_ff_dtls__policy_party'
  - 'stg2_op_lnk__ocp_interested_parties__policy_party'
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__policy_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_party_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__policy_party'
  - 'stg2_mp_lnk__pd_prop_sp_pv__policy_party'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr_party_relation__policy_party'
  - 'stg2_mt_lnk__uwr_pol_prp_party_relation__policy_party'
  - 'stg2_mt_lnk__uwr_pol_policy_relation__policy_party'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr__policy_party'
  - 'stg2_mt_lnk__uwr_pol_prp__policy_party'
src_pk: 'POLICY_PARTY_HKEY'
src_fk:
  - 'POLICY_HKEY'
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
