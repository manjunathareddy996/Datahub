{{ config(materialized='incremental') }}
-- LNK_AGREEMENT_PRODUCT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_agreement_product feeds): opus_travel (8).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (AGREEMENT | PRODUCT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_product'
  - 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_product_2'
  - 'stg2_ot_lnk__ba_trv_plan_mst__agreement_product'
  - 'stg2_ot_lnk__bjaz_trv_detls_extn__agreement_product'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_product'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_product_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_product_3'
  - 'stg2_ot_lnk__bjaz_trv_rate_master__agreement_product'
src_pk: 'AGREEMENT_PRODUCT_HKEY'
src_fk:
  - 'AGREEMENT_HKEY'
  - 'PRODUCT_HKEY'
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
