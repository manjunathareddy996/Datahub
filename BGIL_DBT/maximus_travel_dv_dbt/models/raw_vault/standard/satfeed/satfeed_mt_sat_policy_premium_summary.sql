{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_rskp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_polp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prevpol') }}
-- depends_on: {{ ref('stg2_mt__uwr_prem') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_POLICY_PREMIUM_SUMMARY (HUB_POLICY grain).
-- Replaces the former UNION ALL of 5 feeders: ONE row per POLICY_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_classification). The macro reads the stg2 views
-- by physical name, so the depends_on lines above give dbt the run order.
-- Each feeder keeps its own role key column (prevpol feeds via POLICY_HKEY__PREVIOUS_POLICY) and maps only
-- the columns its stg2 really populates (null-padded columns are left out, so they never win a coalesce).
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t4 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__uwr_pol',
        'alias': 't0',
        'key_column': 'POLICY_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'GROSS_PREMIUM', 'tgt': 'gross_premium'},
            {'src': 'NET_PREMIUM', 'tgt': 'net_premium'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't1',
        'key_column': 'POLICY_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PREMIUM_OUTSTANDING', 'tgt': 'premium_outstanding'},
            {'src': 'TOTAL_PREMIUM_COLLECTED', 'tgt': 'total_premium_collected'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_polp_sp_pv',
        'alias': 't2',
        'key_column': 'POLICY_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'BASE_PREMIUM', 'tgt': 'base_premium'},
            {'src': 'GROSS_PREMIUM', 'tgt': 'gross_premium'},
            {'src': 'LOADING_AMOUNT', 'tgt': 'loading_amount'},
            {'src': 'NET_PREMIUM', 'tgt': 'net_premium'},
            {'src': 'REFUND_AMOUNT', 'tgt': 'refund_amount'},
            {'src': 'TOTAL_PREMIUM_COLLECTED', 'tgt': 'total_premium_collected'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prevpol',
        'alias': 't3',
        'key_column': 'POLICY_HKEY__PREVIOUS_POLICY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'GROSS_PREMIUM', 'tgt': 'gross_premium'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PREVIOUS_POLICY_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_prem',
        'alias': 't4',
        'key_column': 'POLICY_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'PREMIUM_OUTSTANDING', 'tgt': 'premium_outstanding'},
            {'src': 'TOTAL_PREMIUM_COLLECTED', 'tgt': 'total_premium_collected'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_PREMIUM_DETAILS'
    }
] -%}
{%- set output_columns = ['base_premium', 'gross_premium', 'loading_amount', 'net_premium', 'premium_outstanding', 'refund_amount', 'total_premium_collected'] -%}
{%- set coalesce_rules = {
    'base_premium': ['t2'],
    'gross_premium': ['t0', 't2', 't3'],
    'loading_amount': ['t2'],
    'net_premium': ['t0', 't2'],
    'premium_outstanding': ['t1', 't4'],
    'refund_amount': ['t2'],
    'total_premium_collected': ['t1', 't2', 't4']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as POLICY_HKEY,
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
    target_sat='sat_policy_premium_summary'
) }}
) s
