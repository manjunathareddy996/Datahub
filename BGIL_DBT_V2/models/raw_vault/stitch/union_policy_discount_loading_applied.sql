{{ config(materialized='view') }}
-- FEED for the merged SAT_POLICY_DISCOUNT_LOADING_APPLIED (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ITEM_CODE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__policy_discount_loading_applied__uwr_pol_ins_rskp_sp_pv, stg2_mt__policy_discount_loading_applied__uwr_pol_polp_msp_msd_prop_pv, stg2_mt__policy_discount_loading_applied__uwr_pol_polp_sp_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     POLICY_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ITEM_CODE,
        AMOUNT_APPLIED,
        APPLICABILITY_INDICATOR,
        ITEM_TYPE,
        PERCENTAGE_APPLIED,
        RELATIVITY_APPLIED,
        RISK_LOADING_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__policy_discount_loading_applied__uwr_pol_ins_rskp_sp_pv') }}
    where POLICY_HKEY is not null
    union all
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ITEM_CODE,
        AMOUNT_APPLIED,
        APPLICABILITY_INDICATOR,
        ITEM_TYPE,
        PERCENTAGE_APPLIED,
        RELATIVITY_APPLIED,
        RISK_LOADING_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__policy_discount_loading_applied__uwr_pol_polp_msp_msd_prop_pv') }}
    where POLICY_HKEY is not null
    union all
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ITEM_CODE,
        AMOUNT_APPLIED,
        APPLICABILITY_INDICATOR,
        ITEM_TYPE,
        PERCENTAGE_APPLIED,
        RELATIVITY_APPLIED,
        RISK_LOADING_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__policy_discount_loading_applied__uwr_pol_polp_sp_pv') }}
    where POLICY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    ITEM_CODE,
    AMOUNT_APPLIED,
    APPLICABILITY_INDICATOR,
    ITEM_TYPE,
    PERCENTAGE_APPLIED,
    RELATIVITY_APPLIED,
    RISK_LOADING_TYPE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by POLICY_HKEY, SOURCE_SYSTEM, ITEM_CODE
    order by LOAD_DATETIME desc
) = 1
