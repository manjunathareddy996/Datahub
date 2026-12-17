{{ config(materialized='incremental') }}
-- HUB_ORG_UNIT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_org_unit feeds): opus_partner (10), opus_travel (5), maximus_partner (2), maximus_travel (10).
-- Added on request (missed by the mapping): opus_partner BJAZ_BRANCH_MASTER (key branch_code).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__bjaz_t_ckyc_otp__org_unit'
  - 'stg2_op_hub__bjaz_t_ckyc_search__org_unit'
  - 'stg2_op_hub__bjaz_t_ekyc__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_auth__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_details__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_incoming__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_name_match__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_ocr__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_poa_document__org_unit'
  - 'stg2_op_hub__bjaz_t_kyc_poi_document__org_unit'
  - 'stg2_op_hub__bjaz_branch_master__org_unit'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__org_unit_co_org_unit'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__org_unit_location_code'
  - 'stg2_ot_hub__bjaz_trv_loader_data__org_unit'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__org_unit_coorgunit'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__org_unit_locationcode'
  - 'stg2_mp_hub__pd_prop_msdp_pv__org_unit'
  - 'stg2_mp_hub__pd_prop_sp_pv__org_unit'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__org_unit_company'
  - 'stg2_mt_hub__clm_clmd_clmap_pv__org_unit_operating_hub'
  - 'stg2_mt_hub__uwr_pol__org_unit'
  - 'stg2_mt_hub__uwr_pol_off__org_unit'
  - 'stg2_mt_hub__uwr_pol_off_oa__org_unit_office_address'
  - 'stg2_mt_hub__uwr_pol_off_oa_address_prop_pv__org_unit'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__org_unit'
  - 'stg2_mt_hub__uwr_pol_prp_pp_sp_pv__org_unit_servicing_branch'
  - 'stg2_mt_hub__uwr_qpd__org_unit_policy_issuing_branch'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__org_unit'
src_pk: 'ORG_UNIT_HKEY'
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
