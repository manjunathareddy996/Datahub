{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL stitch view for SAT_PRODUCT_DEFINITION (HUB_PRODUCT grain).
-- 3 table(s) contributing at this grain. Uses the stitch_incremental macro.
-- Replaces the UNION of stg2_product_definition_ba_trv_data_policy_dtls, stg2_product_definition_ba_trv_plan_mst
-- and stg2_product_definition_bjaz_trv_loader_data in sat_product_definition: ONE row per product key.
-- Key = the same BK those stg2s (and the HUB_PRODUCT feeds stg2_hub_ba_trv_data_policy_dtls__product_product_code,
-- stg2_hub_ba_trv_plan_mst__product, stg2_hub_bjaz_trv_loader_data__product) use, so PRODUCT_HKEY values are unchanged:
--   t0 BA_TRV_DATA_POLICY_DTLS: product_code
--   t1 BA_TRV_PLAN_MST:         plan_no
--   t2 BJAZ_TRV_LOADER_DATA:    plan
-- PRODUCT_STATUS / PRODUCT_DISPLAY_NAME / PRODUCT_CODE only come from BA_TRV_PLAN_MST.
-- Coalesce priority (old union order): t0 -> t1 -> t2.
{%- set sources = [
    {
        'model': 'stg_travel__ba_trv_data_policy_dtls',
        'alias': 't0',
        'key_column': 'product_code',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'travel_category_nm', 'tgt': 'product_category'},
            {'src': 'travel_plan_nm', 'tgt': 'product_name'}
        ],
        'source_tag': 'OPUS_TRAVEL_BA_TRV_DATA_POLICY_DTLS'
    },
    {
        'model': 'stg_travel__ba_trv_plan_mst',
        'alias': 't1',
        'key_column': 'plan_no',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'plan_category_name', 'tgt': 'product_category'},
            {'src': 'product_4digit_code', 'tgt': 'product_code'},
            {'src': 'plan_disp_name', 'tgt': 'product_display_name'},
            {'src': 'plan_name', 'tgt': 'product_name'},
            {'src': 'active_status', 'tgt': 'product_status'}
        ],
        'source_tag': 'OPUS_TRAVEL_BA_TRV_PLAN_MST'
    },
    {
        'model': 'stg_travel__bjaz_trv_loader_data',
        'alias': 't2',
        'key_column': 'plan',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'travelplancategory', 'tgt': 'product_category'}
        ],
        'source_tag': 'OPUS_TRAVEL_BJAZ_TRV_LOADER_DATA'
    }
] -%}
{%- set output_columns = ['product_category', 'product_code', 'product_display_name', 'product_name', 'product_status'] -%}
{%- set coalesce_rules = {
    'product_category':     ['t0', 't1', 't2'],
    'product_code':         ['t1'],
    'product_display_name': ['t1'],
    'product_name':         ['t0', 't1'],
    'product_status':       ['t1']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_product_definition'
) }}
