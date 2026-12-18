{{ config(materialized='incremental') }}
-- HUB_COVERAGE: one merged hub for Opus + Maximus (partner + travel, and Opus motor). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs: opus (1: BJAZ_MOT_COVER_EXTN, TOP_INDICATOR = 'Y' only; the only Opus coverage source) and maximus_travel (8).
-- The 20 old opus_travel legs were removed on request; their stg2 models are kept for the links that use them.
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_om_hub__bjaz_mot_cover_extn__coverage'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_properties_pv__coverage'
  - 'stg2_mt_hub__uwr_pol_ins_cov__coverage'
  - 'stg2_mt_hub__uwr_pol_ins_cov_covp_msp_msd_prop_pv__coverage'
  - 'stg2_mt_hub__uwr_pol_ins_cov_covp_sp_pv__coverage'
  - 'stg2_mt_hub__uwr_pol_ins_rskp_sp_pv__coverage'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc__coverage'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc_rskc_prop_rl_pv__coverage'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__coverage'
src_pk: 'COVERAGE_HKEY'
src_nk: 'PARENT_BK'
src_extra_columns:
  - 'DBT_RUN_TS'
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.hub(src_pk=metadata_dict['src_pk'],
                    src_nk=metadata_dict['src_nk'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}
