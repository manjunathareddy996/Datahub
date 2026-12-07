{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mp__pd_party_addr_prop_pv') }}
-- depends_on: {{ ref('stg2_mp__pd_prop_sp_pv') }}
-- MAXIMUS PARTNER stitched satfeed for SAT_COMMON_GEO (HUB_LOCATION grain).
-- Replaces the UNION of 2 stg2s in sat_common_geo: ONE row per LOCATION_HKEY, built with the
-- shared stitch_incremental macro (same as satfeed_mp_sat__common_address). The macro reads the stg2
-- views by physical name, so the depends_on lines above give dbt the run order.
-- Each source supplies only the columns it really carries (same split as the old src_column_map):
--   t0 pd_party_addr_prop_pv -> latitude, longitude
--   t1 pd_prop_sp_pv         -> latitude, longitude, region code, region name
-- source_tag = the stg2's own RECORD_SOURCE (actual source table), so RECORD_SOURCE in the sat
-- still names the real table(s); a key fed by both tables gets them comma-joined.
-- Coalesce priority per column (first non-null wins): t0 -> t1 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The 2 stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mp__pd_party_addr_prop_pv',
        'alias': 't0',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'LATITUDE', 'tgt': 'latitude'},
            {'src': 'LONGITUDE', 'tgt': 'longitude'}
        ],
        'source_tag': 'MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'LATITUDE', 'tgt': 'latitude'},
            {'src': 'LONGITUDE', 'tgt': 'longitude'},
            {'src': 'REGION_CODE', 'tgt': 'region_code'},
            {'src': 'REGION_NAME', 'tgt': 'region_name'}
        ],
        'source_tag': 'MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['latitude', 'longitude', 'region_code', 'region_name'] -%}
{%- set coalesce_rules = {
    'latitude':    ['t0', 't1'],
    'longitude':   ['t0', 't1'],
    'region_code':  ['t1'],
    'region_name': ['t1']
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
