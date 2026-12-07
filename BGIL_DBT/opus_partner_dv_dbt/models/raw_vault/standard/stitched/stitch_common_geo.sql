{{ config(materialized='view') }}
-- PARTNER STANDARD-MODEL stitch view for SAT_COMMON_GEO (HUB_LOCATION grain).
-- 2 table(s) contributing at this grain.
-- Uses the stitch_incremental macro. Split out of the former shared stitch
-- stitch_shared__common_admin_geography_common_geo so that this sat has its OWN watermark
-- (target_sat='sat_common_geo'): a rebuild of SAT_COMMON_GEO now restarts from the sentinel.
-- Key (pincode) unchanged, so LOCATION_HKEY values are the same as before.
{%- set sources = [
    {
        'model': 'stg_partner__bjaz_pincode',
        'alias': 't0',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'zone1', 'tgt': 'region_code'},
            {'src': 'state', 'tgt': 'region_name'},
            {'src': 'zone2', 'tgt': 'sub_zone_code'},
            {'src': 'zone', 'tgt': 'zone_code'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE'
    },
    {
        'model': 'stg_partner__bjaz_pincode_master',
        'alias': 't1',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'zone1', 'tgt': 'region_code'},
            {'src': 'state', 'tgt': 'region_name'},
            {'src': 'zone2', 'tgt': 'sub_zone_code'},
            {'src': 'zone_pin', 'tgt': 'zone_code'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE_MASTER'
    }
] -%}
{%- set output_columns = ['region_code', 'region_name', 'sub_zone_code', 'zone_code'] -%}
{%- set coalesce_rules = {
    'region_code':   ['t0', 't1'],
    'region_name':   ['t0', 't1'],
    'sub_zone_code': ['t0', 't1'],
    'zone_code':     ['t0', 't1']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_geo'
) }}
