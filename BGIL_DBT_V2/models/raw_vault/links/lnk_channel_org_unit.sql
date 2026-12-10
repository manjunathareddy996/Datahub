{{ config(materialized='incremental') }}
-- LNK_CHANNEL_ORG_UNIT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_channel_org_unit feeds): maximus_partner (1), maximus_travel (2).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (DISTRIBUTION_CHANNEL | ORG_UNIT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_mp_lnk__pd_prop_sp_pv__channel_org_unit'
  - 'stg2_mt_lnk__uwr_pol_polp_sp_pv__channel_org_unit'
  - 'stg2_mt_lnk__uwr_qpd_polp_rl_pv__channel_org_unit'
src_pk: 'CHANNEL_ORG_UNIT_HKEY'
src_fk:
  - 'DISTRIBUTION_CHANNEL_HKEY'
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
