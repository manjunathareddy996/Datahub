{{ config(materialized='incremental') }}
-- LNK_POLICY_RISK_OBJECT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_policy_risk_object feeds): opus_travel (6), maximus_travel (2).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (POLICY | RISK_OBJECT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_risk_object'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_risk_object_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_risk_object_3'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_risk_object_4'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__policy_risk_object_5'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__policy_risk_object'
  - 'stg2_mt_lnk__uwr_pol_ins_cov_covp_sp_pv__policy_risk_object'
  - 'stg2_mt_lnk__uwr_pol_polp_msp_msd_prop_pv__policy_risk_object'
src_pk: 'POLICY_RISK_OBJECT_HKEY'
src_fk:
  - 'POLICY_HKEY'
  - 'RISK_OBJECT_HKEY'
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
