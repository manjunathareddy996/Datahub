{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pp_sp_pv') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_COMMON_CLASSIFICATION (HUB_PARTY grain).
-- Replaces the former UNION ALL of 3 feeders: ONE row per PARTY_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_address). The macro reads the stg2 views
-- by physical name, so the depends_on lines above give dbt the run order.
-- Each feeder keeps its own role key column and maps only the columns its stg2 really populates
-- (null-padded columns are left out, so they never win a coalesce).
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t2 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_column': 'PARTY_HKEY__CLAIMANT_CUSTOMER',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CATEGORY_CODE', 'tgt': 'category_code'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_column': 'PARTY_HKEY__INSURED_MEMBER',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CATEGORY_CODE', 'tgt': 'category_code'},
            {'src': 'SEGMENT_NAME', 'tgt': 'segment_name'},
            {'src': 'TIER_CODE', 'tgt': 'tier_code'},
            {'src': 'VALUE_BAND', 'tgt': 'value_band'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't2',
        'key_column': 'PARTY_HKEY__PROPOSER',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CATEGORY_CODE', 'tgt': 'category_code'},
            {'src': 'SEGMENT_NAME', 'tgt': 'segment_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['category_code', 'segment_name', 'tier_code', 'value_band'] -%}
{%- set coalesce_rules = {
    'category_code': ['t0', 't1', 't2'],
    'segment_name': ['t1', 't2'],
    'tier_code': ['t1'],
    'value_band': ['t1']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as PARTY_HKEY,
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
    target_sat='sat_common_classification'
) }}
) s
