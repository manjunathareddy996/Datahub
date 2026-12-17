{{ config(materialized='incremental') }}
-- HUB_FINANCIAL_ACCOUNT: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_financial_account feeds): opus_travel (1), maximus_partner (1).
-- Added on request (missed by the mapping): opus_partner AZBJ_PARTNER_EXTN (key account_no).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__azbj_partner_extn__financial_account'
  - 'stg2_ot_hub__bjaz_trv_loader_data__financial_account'
  - 'stg2_mp_hub__pd_prop_msdp_pv__financial_account'
src_pk: 'FINANCIAL_ACCOUNT_HKEY'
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
