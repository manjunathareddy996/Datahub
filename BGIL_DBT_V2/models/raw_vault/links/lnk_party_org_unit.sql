{{ config(materialized='incremental') }}
-- LNK_PARTY_ORG_UNIT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_party_org_unit feeds): opus_partner (10), maximus_partner (2), maximus_travel (1).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (PARTY | ORG_UNIT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__bjaz_t_ckyc_otp__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_ckyc_search__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_ekyc__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_auth__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_details__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_incoming__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_name_match__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_ocr__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_poa_document__party_org_unit'
  - 'stg2_op_lnk__bjaz_t_kyc_poi_document__party_org_unit'
  - 'stg2_mp_lnk__pd_prop_msdp_pv__party_org_unit'
  - 'stg2_mp_lnk__pd_prop_sp_pv__party_org_unit'
  - 'stg2_mt_lnk__uwr_qpd__party_org_unit'
src_pk: 'PARTY_ORG_UNIT_HKEY'
src_fk:
  - 'PARTY_HKEY'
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
