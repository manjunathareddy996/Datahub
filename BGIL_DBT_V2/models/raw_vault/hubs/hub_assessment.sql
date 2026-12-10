{{ config(materialized='incremental') }}
-- HUB_ASSESSMENT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_assessment feeds): opus_travel (2), maximus_travel (3).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__assessment'
  - 'stg2_ot_hub__bjaz_trv_loader_data__assessment'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__assessment'
  - 'stg2_mt_hub__uwr_pol_tele__assessment_tele_verification'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__assessment'
src_pk: 'ASSESSMENT_HKEY'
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
