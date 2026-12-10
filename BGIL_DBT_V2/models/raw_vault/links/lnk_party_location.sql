{{ config(materialized='incremental') }}
-- LNK_PARTY_LOCATION: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_party_location feeds): opus_partner (6), opus_travel (3), maximus_partner (2), maximus_travel (9).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (PARTY | LOCATION). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__azbj_partner_extn__party_location'
  - 'stg2_op_lnk__bjaz_clm_supp_extn__party_location'
  - 'stg2_op_lnk__bjaz_cp_address_link__party_location'
  - 'stg2_op_lnk__clm_suppliers__party_location'
  - 'stg2_op_lnk__cp_partners__party_location'
  - 'stg2_op_lnk__ocp_interested_parties__party_location'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__party_location'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__party_location_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__party_location'
  - 'stg2_mp_lnk__pd_addr__party_location'
  - 'stg2_mp_lnk__pd_prop_sp_pv__party_location'
  - 'stg2_mt_lnk__clm_clmd_clmap_pv__party_location'
  - 'stg2_mt_lnk__uwr_pol_prp_pp_sp_pv__party_location'
  - 'stg2_mt_lnk__uwr_pol_prp_pp_sp_pv__party_location_2'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr_pa_address_prop_pv__party_location'
  - 'stg2_mt_lnk__uwr_pol_prp_pa_address_prop_pv__party_location'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr_pp_sp_pv__party_location'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr_pp_sp_pv__party_location_2'
  - 'stg2_mt_lnk__uwr_pol_ins_mbr_pa__party_location'
  - 'stg2_mt_lnk__uwr_pol_prp_pa__party_location'
src_pk: 'PARTY_LOCATION_HKEY'
src_fk:
  - 'PARTY_HKEY'
  - 'LOCATION_HKEY'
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
