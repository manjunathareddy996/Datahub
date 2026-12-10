{{ config(materialized='incremental') }}
-- LNK_PRODUCT_COVERAGE: one merged link for Opus + Maximus (partner + travel). No per-LOB links.
-- automate_dv.link takes a list of source_models, so every stg2 link stage feeds it directly.
-- Legs (from the old builds' lnk_product_coverage feeds): opus_travel (18), maximus_travel (2).
-- Link-key parts are the old expressions, in ONE fixed order for every source: the order of the
-- entities in the link name (PRODUCT | COVERAGE). RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_2'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_3'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_4'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_5'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_6'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_7'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_8'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_9'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_10'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_11'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_12'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_13'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_14'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_15'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_16'
  - 'stg2_ot_lnk__bjaz_trv_loader_data__product_coverage_17'
  - 'stg2_ot_lnk__bjaz_trv_plan__product_coverage'
  - 'stg2_mt_lnk__uwr_pol_ins_rskp_sp_pv__product_coverage'
  - 'stg2_mt_lnk__uwr_qpd_rskl_rskp_rl_pv__product_coverage'
src_pk: 'PRODUCT_COVERAGE_HKEY'
src_fk:
  - 'PRODUCT_HKEY'
  - 'COVERAGE_HKEY'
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
