{{ config(materialized='incremental') }}
-- HUB_FINANCIAL_TRANSACTION: one merged hub for Opus + Maximus (partner + travel). No per-LOB hubs.
-- automate_dv.hub takes a list of source_models, so every stg2 hub stage feeds it directly.
-- Legs (from the old builds' hub_financial_transaction feeds): opus_travel (3), maximus_travel (10).
-- Added on request (missed by the mapping): opus_partner OCP_POLICY_VERSIONS (key movement_batch_id).
-- Old legs that read a stitch_incremental view are expanded to one leg per stitch source.
-- RECORD_SOURCE = 'OPUS' / 'MAXIMUS'.
{%- set yaml_metadata -%}
source_model:
  - 'stg2_op_hub__ocp_policy_versions__financial_transaction'
  - 'stg2_ot_hub__ba_trv_data_policy_dtls__financial_transaction'
  - 'stg2_ot_hub__bjaz_trv_loader_data__financial_transaction'
  - 'stg2_ot_hub__bjaz_trv_loader_log_table__financial_transaction_degenerate'
  - 'stg2_mt_hub__clm_clmd_clmpay_payp_pv__financial_transaction_claim_payment'
  - 'stg2_mt_hub__clm_clmd_clmpay_payp_pv__sat_fintxn_tax__financial_transaction_claim_payment'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__financial_transaction_claim_bill_invoice'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__financial_transaction_claim_payment'
  - 'stg2_mt_hub__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax__financial_transaction_claim_bill_invoice'
  - 'stg2_mt_hub__uwr_pol_policy_payment_information__financial_transaction'
  - 'stg2_mt_hub__uwr_pol_polp_sp_pv__financial_transaction_policy_premium'
  - 'stg2_mt_hub__uwr_qpd__financial_transaction_quote_premium'
  - 'stg2_mt_hub__uwr_qpd_polp_rl_pv__financial_transaction_quote_premium'
  - 'stg2_mt_hub__uwr_qpd_rskl__financial_transaction_quote_risk_premium'
src_pk: 'FINANCIAL_TRANSACTION_HKEY'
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
