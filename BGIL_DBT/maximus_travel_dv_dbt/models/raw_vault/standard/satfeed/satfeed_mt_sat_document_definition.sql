{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clma_msp_msd_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_clmcov_msd_prop_pv') }}
-- depends_on: {{ ref('stg2_mt__clm_clmd_doc') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_doc') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_doc') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_document_detail') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_polp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_document_detail') }}
-- depends_on: {{ ref('stg2_mt__uwr_qpd_polp_rl_pv') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_DOCUMENT_DEFINITION (HUB_DOCUMENT grain).
-- Replaces the former UNION ALL of 10 feeders: ONE row per DOCUMENT_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_classification). The macro reads the stg2
-- views by physical name, so the depends_on lines above give dbt the run order.
-- Each feeder keeps its own role key column and maps only the columns its stg2 really populates
-- (null-padded columns are left out, so they never win a coalesce).
-- RECORD_VALID_INDICATOR is no longer carried: its only source (ISVALID on the claim attribute
-- properties pivot view) was removed from the source system.
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by several feeders gets
-- them comma-joined. Coalesce priority per column = feeder order t0 -> t9 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- ISSUE_DATE / RECEIVED_DATE: stitch_incremental emits every column as text, so they are
-- cast to TIMESTAMP_NTZ in the select below (plain cast, no TRY_TO_*, so bad values fail loudly).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't0',
        'key_column': 'DOCUMENT_HKEY__CLAIM_INWARD_DOCUMENT_SET',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'RECEIVED_DATE', 'tgt': 'received_date'},
            {'src': 'SOURCE_CHANNEL', 'tgt': 'source_channel'},
            {'src': 'COURIER_NAME', 'tgt': 'courier_name'},
            {'src': 'DOCUMENT_DETAILS_TEXT', 'tgt': 'document_details_text'},
            {'src': 'PROOF_OF_DELIVERY_NUMBER', 'tgt': 'proof_of_delivery_number'},
            {'src': 'SENDER_NAME', 'tgt': 'sender_name'},
            {'src': 'SPECIAL_ENCLOSURES_DETAILS', 'tgt': 'special_enclosures_details'},
            {'src': 'SPECIAL_ENCLOSURES_INDICATOR', 'tgt': 'special_enclosures_indicator'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_column': 'DOCUMENT_HKEY__CLAIM_INWARD_DOCUMENT_SET',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'RECEIVED_DATE', 'tgt': 'received_date'},
            {'src': 'SOURCE_CHANNEL', 'tgt': 'source_channel'},
            {'src': 'COURIER_NAME', 'tgt': 'courier_name'},
            {'src': 'DOCUMENT_DETAILS_TEXT', 'tgt': 'document_details_text'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_clmcov_msd_prop_pv',
        'alias': 't2',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'RECEIVED_DATE', 'tgt': 'received_date'},
            {'src': 'SOURCE_CHANNEL', 'tgt': 'source_channel'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__clm_clmd_doc',
        'alias': 't3',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'ISSUE_DATE', 'tgt': 'issue_date'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_doc',
        'alias': 't4',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'ISSUE_DATE', 'tgt': 'issue_date'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_doc',
        'alias': 't5',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'ISSUE_DATE', 'tgt': 'issue_date'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_document_detail',
        'alias': 't6',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'ISSUE_DATE', 'tgt': 'issue_date'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_DOCUMENT_DETAIL'
    },
    {
        'model': 'stg2_mt__uwr_pol_polp_sp_pv',
        'alias': 't7',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_REFERENCE_NUMBER', 'tgt': 'document_reference_number'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_document_detail',
        'alias': 't8',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_NAME', 'tgt': 'document_name'},
            {'src': 'DOCUMENT_TYPE', 'tgt': 'document_type'},
            {'src': 'ISSUE_DATE', 'tgt': 'issue_date'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_DOCUMENT_DETAIL'
    },
    {
        'model': 'stg2_mt__uwr_qpd_polp_rl_pv',
        'alias': 't9',
        'key_column': 'DOCUMENT_HKEY',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'DOCUMENT_REFERENCE_NUMBER', 'tgt': 'document_reference_number'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['courier_name', 'document_details_text', 'document_name', 'document_reference_number', 'document_type', 'issue_date', 'proof_of_delivery_number', 'received_date', 'sender_name', 'source_channel', 'special_enclosures_details', 'special_enclosures_indicator'] -%}
{%- set coalesce_rules = {
    'courier_name': ['t0', 't1'],
    'document_details_text': ['t0', 't1'],
    'document_name': ['t2', 't3', 't4', 't5', 't6', 't8'],
    'document_reference_number': ['t7', 't9'],
    'document_type': ['t0', 't1', 't2', 't3', 't4', 't5', 't6', 't8'],
    'issue_date': ['t3', 't4', 't5', 't6', 't8'],
    'proof_of_delivery_number': ['t0'],
    'received_date': ['t0', 't1', 't2'],
    'sender_name': ['t0'],
    'source_channel': ['t0', 't1', 't2'],
    'special_enclosures_details': ['t0'],
    'special_enclosures_indicator': ['t0']
} -%}
{%- set payload = output_columns | map('upper') | list %}
{%- set date_columns = ['ISSUE_DATE', 'RECEIVED_DATE'] %}
select
    s.parent_bk as DOCUMENT_HKEY,
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    {%- for col in payload %}
    {% if col in date_columns %}s.{{ col }}::timestamp_ntz{% else %}s.{{ col }}{% endif %} as {{ col }},
    {%- endfor %}
    s.inc_job_updated_at as LOAD_DATETIME,
    s.record_source as RECORD_SOURCE
from (
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_document_definition'
) }}
) s
