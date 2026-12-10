{{ config(materialized='incremental') }}
-- HUB_QUOTE: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_quote feeds): opus_travel (1), maximus_travel (15).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__quote'
  - 'stg2_mt_hub__uwr_pol__quote'
  - 'stg2_mt_hub__uwr_pol_ins_mbr_pp_sp_pv__quote'
  - 'stg2_mt_hub__uwr_qpd__quote'
  - 'stg2_mt_hub__uwr_qpd_polp__quote'
  - 'stg2_mt_hub__uwr_qpd_polp_msp_imsd_inp_pv__quote'
  - 'stg2_mt_hub__uwr_qpd_polp_msp_imsd_inp_pv__sat_quote_rating_input__quote'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__quote'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__sat_quote_rating_input__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_msp_imsd_inp_pv__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc_rskc_prop__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskc_rskc_prop_rl_pv__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskp__quote'
  - 'stg2_mt_hub__uwr_qpd_rskl_rskp_rl_pv__quote'
src_pk: 'QUOTE_HKEY'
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
