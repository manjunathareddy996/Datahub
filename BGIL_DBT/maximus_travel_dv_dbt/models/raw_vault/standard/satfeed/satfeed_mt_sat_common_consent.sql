{{ config(materialized='view') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
-- depends_on: {{ ref('stg2_mt__uwr_pol_prp_pp_sp_pv') }}
-- MAXIMUS TRAVEL stitched satfeed for SAT_COMMON_CONSENT (HUB_PARTY grain).
-- Replaces the former UNION ALL of 3 feeders: ONE row per PARTY_HKEY, built with the shared
-- stitch_incremental macro (same as satfeed_mt_sat_common_classification). The macro reads the stg2
-- views by physical name, so the depends_on lines above give dbt the run order.
-- Each feeder keeps its own role key column and maps only the columns its stg2 really populates
-- (null-padded columns are left out, so they never win a coalesce):
--   t0 insured member -> consent given, data sharing consent
--   t1 proposer       -> consent given
-- The former claim feeder (stg2_mt__clm_clmd_clmap_pv, PARTY_HKEY__CLAIMANT_CUSTOMER) is dropped: its only
-- column came from CUSTOMER_DIGITAL_CLAIM_FORM_CONSENT_RECEIVED, which was removed from the source view.
-- source_tag = the stg2's own RECORD_SOURCE (actual source table); a key fed by both feeders gets
-- them comma-joined. Coalesce priority per column = t0 -> t1 (same order as the old union).
-- HASHDIFF is computed here over the stitched payload (automate_dv.hash, same form as stage()).
-- The stg2s stay: hubfeeds/links/other sats still read them.
{%- set sources = [
    {
        'model': 'stg2_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't0',
        'key_column': 'PARTY_HKEY__INSURED_MEMBER',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CONSENT_GIVEN_INDICATOR', 'tgt': 'consent_given_indicator'},
            {'src': 'DATA_SHARING_CONSENT_INDICATOR', 'tgt': 'data_sharing_consent_indicator'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg2_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't1',
        'key_column': 'PARTY_HKEY__PROPOSER',
        'ldts_column': 'LOAD_DATETIME',
        'columns': [
            {'src': 'CONSENT_GIVEN_INDICATOR', 'tgt': 'consent_given_indicator'}
        ],
        'source_tag': 'MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['consent_given_indicator', 'data_sharing_consent_indicator'] -%}
{%- set coalesce_rules = {
    'consent_given_indicator': ['t0', 't1'],
    'data_sharing_consent_indicator': ['t0']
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
    target_sat='sat_common_consent'
) }}
) s
