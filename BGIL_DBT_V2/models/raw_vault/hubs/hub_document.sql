{{ config(materialized='incremental') }}
-- HUB_DOCUMENT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_document feeds): opus_partner (3), maximus_partner (1), maximus_travel (14).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__bjaz_t_kyc_ocr__document'
  - 'stg2_op_hub__bjaz_t_kyc_poa_document__document'
  - 'stg2_op_hub__bjaz_t_kyc_poi_document__document'
  - 'stg2_mp_hub__pd_doc__document'
  - 'stg2_mt_hub__clm_clmd_clma_msp_msd_prop_pv__document_claim_inward_document_set'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__document_claim_inward'
  - 'stg2_mt_hub__clm_clmd_clmcov_msd_prop_pv__document'
  - 'stg2_mt_hub__clm_clmd_doc__document'
  - 'stg2_mt_hub__uwr_pol_doc__document'
  - 'stg2_mt_hub__uwr_pol_ins_doc__document'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_document_detail__document'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__document'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__document_previous_certificate'
  - 'stg2_mt_hub__uwr_pol_prp_document_detail__document'
  - 'stg2_mt_hub__uwr_qpd__document'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__document'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__document_previous_certificate'
  - 'stg2_mt_hub__uwr_qpd_rskl__document'
src_pk: 'DOCUMENT_HKEY'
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
