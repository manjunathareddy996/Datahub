{{ config(materialized='incremental') }}
-- HUB_DISTRIBUTION_CHANNEL: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_distribution_channel feeds): opus_partner (2), opus_travel (13), maximus_partner (1), maximus_travel (8).
-- Added on request (missed by the mapping): opus_partner BJAZ_SUB_CHANNEL_MASTER (key org_sub_channel_code).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__bjaz_clm_supp_extn__distribution_channel'
  - 'stg2_op_hub__bjaz_intermediary__distribution_channel'
  - 'stg2_op_hub__bjaz_sub_channel_master__distribution_channel'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__distribution_channel_intermediary_code'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__distribution_channel_partner_id'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__distribution_channel_subagent_code'
  - 'stg2_ot_hub__bjaz_trv_detls_extn__distribution_channel'
  - 'stg2_ot_hub__bjaz_trv_loader_data__distribution_channel_bagicecode'
  - 'stg2_ot_hub__bjaz_trv_loader_data__distribution_channel_bankecode'
  - 'stg2_ot_hub__bjaz_trv_loader_data__distribution_channel_bankrmcode'
  - 'stg2_ot_hub__bjaz_trv_loader_data__distribution_channel_intermediary'
  - 'stg2_ot_hub__bjaz_trv_loader_data__distribution_channel_subimd'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__distribution_channel_dealercode'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__distribution_channel_intermediary'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__distribution_channel_partnerid'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__distribution_channel_subagentcode'
  - 'stg2_mp_hub__pd_prop_sp_pv__distribution_channel'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__distribution_channel_dealer'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__distribution_channel_intermediary'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__distribution_channel'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__distribution_channel'
  - 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__distribution_channel'
  - 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__distribution_channel_v2'
  - 'stg2_mt_hub__uwr_qpd__distribution_channel'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__distribution_channel'
src_pk: 'DISTRIBUTION_CHANNEL_HKEY'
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
