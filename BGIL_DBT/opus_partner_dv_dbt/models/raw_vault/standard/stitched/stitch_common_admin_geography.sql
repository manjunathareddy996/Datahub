{{ config(materialized='view') }}
-- PARTNER STANDARD-MODEL stitch view for SAT_COMMON_ADMIN_GEOGRAPHY (HUB_LOCATION grain).
-- 2 table(s) contributing at this grain.
-- Uses the stitch_incremental macro. Split out of the former shared stitch
-- stitch_shared__common_admin_geography_common_geo so that this sat has its OWN watermark
-- (target_sat='sat_common_admin_geography'): a rebuild of SAT_COMMON_ADMIN_GEOGRAPHY now restarts from the sentinel.
-- Key (pincode) unchanged, so LOCATION_HKEY values are the same as before.
{%- set sources = [
    {
        'model': 'stg_partner__bjaz_pincode',
        'alias': 't0',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'pincode', 'tgt': 'pin_code'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE'
    },
    {
        'model': 'stg_partner__bjaz_pincode_master',
        'alias': 't1',
        'key_column': 'pincode',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'pincode', 'tgt': 'pin_code'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_PINCODE_MASTER'
    }
] -%}
{%- set output_columns = ['pin_code'] -%}
{%- set coalesce_rules = {
    'pin_code': ['t0', 't1']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_admin_geography'
) }}
