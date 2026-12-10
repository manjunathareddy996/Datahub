{{ config(materialized='incremental') }}
-- LNK_POLICY_ORG_UNIT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_policy_org_unit feeds): opus_partner (10), opus_travel (5), maximus_partner (1), maximus_travel (1).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (POLICY | ORG_UNIT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__bjaz_t_ckyc_otp__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_ckyc_search__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_ekyc__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_auth__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_details__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_incoming__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_name_match__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_org_unit'
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__policy_org_unit'
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__policy_org_unit_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_org_unit'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__policy_org_unit'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__policy_org_unit_2'
  - 'stg2_mp_lnk__pd_prop_sp_pv__policy_org_unit'
  - 'stg2_mt_lnk__uwr_pol__policy_org_unit'
src_pk: 'POLICY_ORG_UNIT_HKEY'
src_fk:
  - 'POLICY_HKEY'
  - 'ORG_UNIT_HKEY'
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
