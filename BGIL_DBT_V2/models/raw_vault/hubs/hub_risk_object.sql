{{ config(materialized='incremental') }}
-- HUB_RISK_OBJECT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_risk_object feeds): opus_partner (1), opus_travel (6), maximus_travel (12).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__clm_interested_parties__risk_object'
  - 'stg2_ot_hub__bjaz_trv_loader_data__risk_object_member1'
  - 'stg2_ot_hub__bjaz_trv_loader_data__risk_object_member2'
  - 'stg2_ot_hub__bjaz_trv_loader_data__risk_object_member3'
  - 'stg2_ot_hub__bjaz_trv_loader_data__risk_object_member4'
  - 'stg2_ot_hub__bjaz_trv_loader_data__risk_object_member5'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__risk_object'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__risk_object_claimed_risk_item'
  - 'stg2_mt_hub__clm_clmd_clmrsk__risk_object_claimed_risk_item'
  - 'stg2_mt_hub__uwr_pol_ins__risk_object'
  - 'stg2_mt_hub__uwr_pol_ins_cov_covp_sp_pv__risk_object'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_msp_msd_prop_pv__risk_object'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__risk_object'
  - 'stg2_mt_hub__uwr_pol_polp_msp_msd_prop_pv__risk_object'
  - 'stg2_mt_hub__uwr_qpd_rskl__risk_object'
  - 'stg2_mt_hub__uwr_qpd_rskl_msp_imsd_inp_pv__risk_object'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc__risk_object'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc_rskc_prop_rl_pv__risk_object'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__risk_object'
src_pk: 'RISK_OBJECT_HKEY'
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
