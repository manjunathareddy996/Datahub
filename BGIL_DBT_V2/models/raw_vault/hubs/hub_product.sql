{{ config(materialized='incremental') }}
-- HUB_PRODUCT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_product feeds): opus_partner (3), opus_travel (10), maximus_partner (1), maximus_travel (8).
-- Added on request (missed by the mapping): opus_partner BJAZ_PRODUCT_MASTER (key product_4digit_code).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__bjaz_ctngy_ff_dtls_extn__product_via_product_definition'
  - 'stg2_op_hub__bjaz_ctngy_pa_mem_dtls__product_via_product_definition'
  - 'stg2_op_hub__bjaz_hm_member_dtls__product_via_product_definition'
  - 'stg2_op_hub__bjaz_product_master__product'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__product_product_code'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__product_travel_plan_no'
  - 'stg2_ot_hub__ba_trv_plan_mst__product'
  - 'stg2_ot_hub__bjaz_trv_detls_extn__product'
  - 'stg2_ot_hub__bjaz_trv_loader_data__product'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__product_planid'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__product_product'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__product_travelplan'
  - 'stg2_ot_hub__bjaz_trv_plan__product'
  - 'stg2_ot_hub__bjaz_trv_rate_master__product'
  - 'stg2_mp_hub__pd_prop_sp_pv__product'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__product'
  - 'stg2_mt_hub__uwr_pol__product'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__product'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__product'
  - 'stg2_mt_hub__uwr_pol_prevpol__product'
  - 'stg2_mt_hub__uwr_qpd__product'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__product'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__product'
src_pk: 'PRODUCT_HKEY'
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
