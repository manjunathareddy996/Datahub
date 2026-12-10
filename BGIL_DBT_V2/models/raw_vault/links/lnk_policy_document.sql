{{ config(materialized='incremental') }}
-- LNK_POLICY_DOCUMENT: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_policy_document feeds): opus_partner (3).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (POLICY | DOCUMENT). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_document'
  - 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_document'
  - 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_document'
src_pk: 'POLICY_DOCUMENT_HKEY'
src_fk:
  - 'POLICY_HKEY'
  - 'DOCUMENT_HKEY'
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
