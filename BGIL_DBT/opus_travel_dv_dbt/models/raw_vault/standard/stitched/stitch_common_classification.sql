{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL stitch view for SAT_COMMON_CLASSIFICATION (HUB_PARTY grain, payer anchor).
-- 2 table(s) contributing at this grain. Uses the stitch_incremental macro.
-- Replaces the UNION of stg2_common_classification_ba_trv_data_policy_dtls_payer and
-- stg2_common_classification_bjaz_trv_loader_data_payer in sat_common_classification: ONE row per party.
-- Keys are the same payer ids the HUB_PARTY feeds use, so PARTY_HKEY values are unchanged:
--   t0 BA_TRV_DATA_POLICY_DTLS: payer_part_id   (CATEGORY_CODE <- user_type)
--   t1 BJAZ_TRV_LOADER_DATA:    premiumpayerid  (CATEGORY_CODE <- customertype)
-- Coalesce priority: t0 -> t1.
{%- set sources = [
    {
        'model': 'stg_travel__ba_trv_data_policy_dtls',
        'alias': 't0',
        'key_column': 'payer_part_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'user_type', 'tgt': 'category_code'}
        ],
        'source_tag': 'OPUS_TRAVEL_BA_TRV_DATA_POLICY_DTLS'
    },
    {
        'model': 'stg_travel__bjaz_trv_loader_data',
        'alias': 't1',
        'key_column': 'premiumpayerid',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'customertype', 'tgt': 'category_code'}
        ],
        'source_tag': 'OPUS_TRAVEL_BJAZ_TRV_LOADER_DATA'
    }
] -%}
{%- set output_columns = ['category_code'] -%}
{%- set coalesce_rules = {
    'category_code': ['t0', 't1']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_classification'
) }}
