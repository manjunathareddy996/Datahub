{{ config(materialized='incremental') }}
-- LNK_RISK_OBJECT_LOCATION: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_risk_object_location feeds): opus_travel (6), maximus_travel (1).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (RISK_OBJECT | LOCATION). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_location'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_location_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_location_3'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_location_4'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__risk_object_location_5'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__risk_object_location'
  - 'stg2_mt_lnk__uwr_qpd_rskl__risk_object_location'
src_pk: 'RISK_OBJECT_LOCATION_HKEY'
src_fk:
  - 'RISK_OBJECT_HKEY'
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
