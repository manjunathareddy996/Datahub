{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mp__pd_addr') }}
-- depends_on: {{ ref('stg2_mp__pd_party_addr_prop_pv') }}
-- depends_on: {{ ref('stg2_mp__pd_prop_sp_pv') }}
-- MAXIMUS PARTNER stitched satfeed for SAT_COMMON_ADDRESS (HUB_LOCATION grain).
-- Replaces the UNION of 3 stg2s in sat_common_address: ONE row per LOCATION_HKEY, built with the
-- shared stitch_incremental macro (same as the opus_partner stitches). The macro reads the stg2
-- views by physical name, so the depends_on lines above give dbt the run order.
-- Each source supplies only the columns it really carries (same split as the old src_column_map).
-- source_tag = the stg2's own RECORD_SOURCE (actual source table), so RECORD_SOURCE in the sat
-- still names the real table(s); a key fed by several tables gets them comma-joined.
-- Coalesce priority per column (first non-null wins): t0 pd_addr -> t1 pd_party_addr_prop_pv -> t2 pd_prop_sp_pv.
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The 3 stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mp__pd_addr',
        'alias': 't0',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'ADDRESS_LINE_2', 'tgt': 'address_line_2'},
            {'src': 'ADDRESS_LINE_3', 'tgt': 'address_line_3'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'COUNTRY_NAME', 'tgt': 'country_name'},
            {'src': 'DISTRICT', 'tgt': 'district'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS'
    },
    {
        'model': 'stg2_mp__pd_party_addr_prop_pv',
        'alias': 't1',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'LANDMARK', 'tgt': 'landmark'},
            {'src': 'LOCALITY', 'tgt': 'locality'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'POST_OFFICE_NAME', 'tgt': 'post_office_name'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mp__pd_prop_sp_pv',
        'alias': 't2',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'ADDRESS_LINE_2', 'tgt': 'address_line_2'},
            {'src': 'ADDRESS_LINE_3', 'tgt': 'address_line_3'},
            {'src': 'CARE_OF_NAME', 'tgt': 'care_of_name'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'COUNTRY_NAME', 'tgt': 'country_name'},
            {'src': 'DISTRICT', 'tgt': 'district'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['address_line_1', 'address_line_2', 'address_line_3', 'care_of_name', 'city', 'country_name', 'district', 'landmark', 'locality', 'postal_code', 'post_office_name', 'state_name'] -%}
{%- set coalesce_rules = {
    'address_line_1':   ['t0', 't2'],
    'address_line_2':   ['t0', 't2'],
    'address_line_3':   ['t0', 't2'],
    'care_of_name':     ['t2'],
    'city':             ['t0', 't1', 't2'],
    'country_name':     ['t0', 't2'],
    'district':         ['t0', 't2'],
    'landmark':         ['t1'],
    'locality':         ['t1'],
    'postal_code':      ['t0', 't1', 't2'],
    'post_office_name': ['t1'],
    'state_name':       ['t0', 't1', 't2']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as LOCATION_HKEY,
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    {%- for col in payload %}
    s.{{ col }} as {{ col }},
    {%- endfor %}
    IFF(s.ADDRESS_LINE_1 IS NULL AND s.ADDRESS_LINE_2 IS NULL AND s.ADDRESS_LINE_3 IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT(REGEXP_REPLACE(s.record_source, 'MAXIMUS_PARTNER_', ''), ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(s.ADDRESS_LINE_1, s.ADDRESS_LINE_2, s.ADDRESS_LINE_3), ', ')))) as ADDRESS,
    s.inc_job_updated_at as LOAD_DATETIME,
    s.record_source as RECORD_SOURCE
from (
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_common_address'
) }}
) s
