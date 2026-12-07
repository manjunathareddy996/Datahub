{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_rskp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_polp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prevpol') }}
-- depends_on: {{ ref('stg2_mt__uwr_qpd_polp_rl_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_qpd_rskl_rskp_rl_pv') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_PRODUCT_DEFINITION (HUB_PRODUCT grain).
-- Replaces the former UNION ALL of 7 feeders: ONE row per PRODUCT_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_classification). The macro reads the stg2 views
-- by physical name, so the depends_on lines above give dbt the run order.
-- Every feeder keys on PRODUCT_HKEY and maps only the columns its stg2 really populates
-- (null-padded columns are left out, so they never win a coalesce).
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t6 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'LINE_OF_BUSINESS', 'tgt': 'line_of_business'},
            {'src': 'PRODUCT_NAME', 'tgt': 'product_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol',
        'alias': 't1',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_NAME', 'tgt': 'product_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't2',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_CATEGORY', 'tgt': 'product_category'},
            {'src': 'PRODUCT_NAME', 'tgt': 'product_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_polp_sp_pv',
        'alias': 't3',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_CATEGORY', 'tgt': 'product_category'},
            {'src': 'UIN', 'tgt': 'uin'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prevpol',
        'alias': 't4',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_NAME', 'tgt': 'product_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PREVIOUS_POLICY_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_qpd_polp_rl_pv',
        'alias': 't5',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_CATEGORY', 'tgt': 'product_category'},
            {'src': 'UIN', 'tgt': 'uin'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't6',
        'key_column': 'PRODUCT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PRODUCT_CATEGORY', 'tgt': 'product_category'},
            {'src': 'PRODUCT_NAME', 'tgt': 'product_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['line_of_business', 'product_category', 'product_name', 'uin'] -%}
{%- set coalesce_rules = {
    'line_of_business': ['t0'],
    'product_category': ['t2', 't3', 't5', 't6'],
    'product_name': ['t0', 't1', 't2', 't4', 't6'],
    'uin': ['t3', 't5']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as PRODUCT_HKEY,
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    {%- for col in payload %}
    s.{{ col }} as {{ col }},
    {%- endfor %}
    s.inc_job_updated_at as LOAD_DATETIME,
    s.record_source as RECORD_SOURCE
from (
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_product_definition'
) }}
) s
