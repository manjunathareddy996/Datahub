{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clma_msp_msd_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmcov_msd_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmrsk_rska_properties_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_disp') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pa') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pa_address_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_off_oa') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_off_oa_address_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pa') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pa_address_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_qpd_rskl') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_COMMON_ADDRESS (HUB_LOCATION grain).
-- Replaces the former UNION ALL of 15 feeders: ONE row per LOCATION_HKEY, built with the shared
-- stitch_incremental macro (same as maximus_partner satfeed_mp_sat__common_address). The macro reads
-- the stg2 views by physical name, so the depends_on lines above give dbt the run order.
-- Each feeder keeps its own role key column (e.g. LOCATION_HKEY__PROPOSER_ADDRESS) and maps only the
-- columns its stg2 really populates (null-padded columns are left out, so they never win a coalesce).
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t14 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/audit/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't0',
        'key_column': 'LOCATION_HKEY__DOCUMENT_INWARD_ORIGIN_ADDRESS',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_column': 'LOCATION_HKEY__CLAIM_REFERENCE_ADDRESS',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'LANDMARK', 'tgt': 'landmark'},
            {'src': 'LOCALITY', 'tgt': 'locality'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'},
            {'src': 'STREET_NAME', 'tgt': 'street_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmcov_msd_prop_pv',
        'alias': 't2',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't3',
        'key_column': 'LOCATION_HKEY__CLAIM_EXPENSE_PARTY_ADDRESS',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't4',
        'key_column': 'LOCATION_HKEY__CLAIM_LOSS_LOCATION',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'COUNTRY_NAME', 'tgt': 'country_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_disp',
        'alias': 't5',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'DISTRICT', 'tgt': 'district'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DISPATCH_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pa',
        'alias': 't6',
        'key_column': 'LOCATION_HKEY__INSURED_MEMBER_ADDRESS',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pa_address_prop_pv',
        'alias': 't7',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't8',
        'key_column': 'LOCATION_HKEY__CORRESPONDENCE_LOCAL',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_off_oa',
        'alias': 't9',
        'key_column': 'LOCATION_HKEY__OFFICE_ADDRESS',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'ADDRESS_LINE_2', 'tgt': 'address_line_2'},
            {'src': 'ADDRESS_LINE_3', 'tgt': 'address_line_3'},
            {'src': 'ADDRESS_TYPE_CODE', 'tgt': 'address_type_code'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'COUNTRY_NAME', 'tgt': 'country_name'},
            {'src': 'DISTRICT', 'tgt': 'district'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_NAME', 'tgt': 'state_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS'
    },
    {
        'model': 'stg2_mt__uwr_pol_off_oa_address_prop_pv',
        'alias': 't10',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_TYPE_CODE', 'tgt': 'address_type_code'},
            {'src': 'LANDMARK', 'tgt': 'landmark'},
            {'src': 'LOCALITY', 'tgt': 'locality'},
            {'src': 'POST_OFFICE_NAME', 'tgt': 'post_office_name'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pa',
        'alias': 't11',
        'key_column': 'LOCATION_HKEY__PROPOSER_ADDRESS',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pa_address_prop_pv',
        'alias': 't12',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't13',
        'key_column': 'LOCATION_HKEY__CORRESPONDENCE_LOCAL',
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
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_qpd_rskl',
        'alias': 't14',
        'key_column': 'LOCATION_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'ADDRESS_LINE_1', 'tgt': 'address_line_1'},
            {'src': 'ADDRESS_LINE_2', 'tgt': 'address_line_2'},
            {'src': 'ADDRESS_LINE_3', 'tgt': 'address_line_3'},
            {'src': 'CITY', 'tgt': 'city'},
            {'src': 'COUNTRY_CODE', 'tgt': 'country_code'},
            {'src': 'POSTAL_CODE', 'tgt': 'postal_code'},
            {'src': 'STATE_CODE', 'tgt': 'state_code'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST'
    }
] -%}
{%- set output_columns = ['address_line_1', 'address_line_2', 'address_line_3', 'address_type_code', 'care_of_name', 'city', 'country_code', 'country_name', 'district', 'landmark', 'locality', 'postal_code', 'post_office_name', 'state_code', 'state_name', 'street_name'] -%}
{%- set coalesce_rules = {
    'address_line_1': ['t1', 't3', 't4', 't5', 't6', 't8', 't9', 't11', 't13', 't14'],
    'address_line_2': ['t6', 't8', 't9', 't11', 't13', 't14'],
    'address_line_3': ['t6', 't8', 't9', 't11', 't13', 't14'],
    'address_type_code': ['t9', 't10'],
    'care_of_name': ['t8', 't13'],
    'city': ['t0', 't1', 't2', 't4', 't5', 't6', 't7', 't8', 't9', 't11', 't12', 't13', 't14'],
    'country_code': ['t14'],
    'country_name': ['t4', 't6', 't8', 't9', 't11', 't13'],
    'district': ['t5', 't6', 't8', 't9', 't11', 't13'],
    'landmark': ['t1', 't7', 't10', 't12'],
    'locality': ['t1', 't7', 't10', 't12'],
    'postal_code': ['t0', 't1', 't2', 't5', 't6', 't7', 't8', 't9', 't11', 't12', 't13', 't14'],
    'post_office_name': ['t7', 't10', 't12'],
    'state_code': ['t14'],
    'state_name': ['t0', 't1', 't2', 't5', 't6', 't7', 't8', 't9', 't11', 't12', 't13'],
    'street_name': ['t1']
} -%}
{%- set payload = output_columns | map('upper') | list %}
select
    s.parent_bk as LOCATION_HKEY,
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    {%- for col in payload %}
    s.{{ col }} as {{ col }},
    {%- endfor %}
    IFF(s.ADDRESS_LINE_1 IS NULL AND s.ADDRESS_LINE_2 IS NULL AND s.ADDRESS_LINE_3 IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT(REGEXP_REPLACE(s.record_source, 'MAXIMUS_TRAVEL_', ''), ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(s.ADDRESS_LINE_1, s.ADDRESS_LINE_2, s.ADDRESS_LINE_3), ', ')))) as ADDRESS,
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
