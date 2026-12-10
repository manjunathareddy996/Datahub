{{ config(materialized='incremental') }}
-- LNK_FINTXN_PARTY: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_fintxn_party feeds): opus_travel (4), maximus_travel (1).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (FINANCIAL_TRANSACTION | PARTY). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__fintxn_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__fintxn_party'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__fintxn_party_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__fintxn_party'
  - 'stg2_mt_lnk__uwr_qpd__fintxn_party'
src_pk: 'FINTXN_PARTY_HKEY'
src_fk:
  - 'FINANCIAL_TRANSACTION_HKEY'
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
