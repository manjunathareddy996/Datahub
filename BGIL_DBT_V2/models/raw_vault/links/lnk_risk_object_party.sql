{{ config(materialized='incremental') }}
-- LNK_RISK_OBJECT_PARTY: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_risk_object_party feeds): opus_partner (1), opus_travel (11), maximus_travel (2).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (RISK_OBJECT | PARTY). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__clm_interested_parties__risk_object_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_3'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_4'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_5'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_6'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_7'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_8'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_9'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_party_10'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__risk_object_party'
  - 'stg2_mt_lnk__uwr_pol_ins_rskp_msp_msd_prop_pv__risk_object_party'
  - 'stg2_mt_lnk__uwr_qpd_rskl_msp_imsd_inp_pv__risk_object_party'
src_pk: 'RISK_OBJECT_PARTY_HKEY'
src_fk:
  - 'RISK_OBJECT_HKEY'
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
