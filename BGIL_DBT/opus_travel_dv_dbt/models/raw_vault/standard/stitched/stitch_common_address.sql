{{ config(materialized='view') }}
-- TRAVEL STANDARD-MODEL stitch view for SAT_COMMON_ADDRESS (HUB_LOCATION grain).
-- 2 table(s) contributing at this grain. Uses the stitch_incremental macro.
-- Replaces the UNION of stg2_common_address_bjaz_trv_loader_data and
-- stg2_common_address_bjaz_trv_loader_log_table in sat_common_address: ONE row per location key.
-- Key = the same address-point content-hash BK those stg2s (and the HUB_LOCATION feeds
-- stg2_hub_bjaz_trv_loader_*__location_addr) use, so LOCATION_HKEY values are unchanged:
--   t0 BJAZ_TRV_LOADER_DATA (proposer):     building|streetname|subareacity|state|pincode
--   t1 BJAZ_TRV_LOADER_LOG_TABLE (insured): building|streetname|city|state|pincode|country
-- COUNTRY_NAME only comes from the log table. Coalesce priority: t0 -> t1.
{%- set sources = [
    {
        'model': 'stg_travel__bjaz_trv_loader_data',
        'alias': 't0',
        'key_column': "coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(subareacity, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '')",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'building', 'tgt': 'building_name'},
            {'src': 'subareacity', 'tgt': 'city'},
            {'src': 'pincode', 'tgt': 'postal_code'},
            {'src': 'state', 'tgt': 'state_name'},
            {'src': 'streetname', 'tgt': 'street_name'}
        ],
        'source_tag': 'OPUS_TRAVEL_BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_travel__bjaz_trv_loader_log_table',
        'alias': 't1',
        'key_column': "coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, '')",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'building', 'tgt': 'building_name'},
            {'src': 'city', 'tgt': 'city'},
            {'src': 'country', 'tgt': 'country_name'},
            {'src': 'pincode', 'tgt': 'postal_code'},
            {'src': 'state', 'tgt': 'state_name'},
            {'src': 'streetname', 'tgt': 'street_name'}
        ],
        'source_tag': 'OPUS_TRAVEL_BJAZ_TRV_LOADER_LOG_TABLE'
    }
] -%}
{%- set output_columns = ['building_name', 'city', 'country_name', 'postal_code', 'state_name', 'street_name'] -%}
{%- set coalesce_rules = {
    'building_name': ['t0', 't1'],
    'city':          ['t0', 't1'],
    'country_name':  ['t1'],
    'postal_code':   ['t0', 't1'],
    'state_name':    ['t0', 't1'],
    'street_name':   ['t0', 't1']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_address'
) }}
