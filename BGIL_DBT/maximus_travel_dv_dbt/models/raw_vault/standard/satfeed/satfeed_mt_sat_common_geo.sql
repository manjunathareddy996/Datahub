{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pa_address_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_off_oa_address_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pa_address_prop_pv') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_COMMON_GEO (HUB_LOCATION grain).
-- Replaces the former UNION ALL of 3 feeders: ONE row per LOCATION_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_address). The macro reads the stg2 views
-- by physical name, so the depends_on lines above give dbt the run order.
-- All 3 feeders (insured member, office, proposer address property pivots) carry the same key
-- column LOCATION_HKEY and fill all 3 geo columns.
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t2 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pa_address_prop_pv',
        'alias': 't0',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ALTITUDE', 'tgt': 'altitude'},
            {'src': 'LATITUDE', 'tgt': 'latitude'},
            {'src': 'LONGITUDE', 'tgt': 'longitude'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_off_oa_address_prop_pv',
        'alias': 't1',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ALTITUDE', 'tgt': 'altitude'},
            {'src': 'LATITUDE', 'tgt': 'latitude'},
            {'src': 'LONGITUDE', 'tgt': 'longitude'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pa_address_prop_pv',
        'alias': 't2',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ALTITUDE', 'tgt': 'altitude'},
            {'src': 'LATITUDE', 'tgt': 'latitude'},
            {'src': 'LONGITUDE', 'tgt': 'longitude'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['altitude', 'latitude', 'longitude'] -%}
{%- set coalesce_rules = {
    'altitude': ['t0', 't1', 't2'],
    'latitude': ['t0', 't1', 't2'],
    'longitude': ['t0', 't1', 't2']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as LOCATION_HKEY,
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
    target_sat='sat_common_geo'
) }}
) s
