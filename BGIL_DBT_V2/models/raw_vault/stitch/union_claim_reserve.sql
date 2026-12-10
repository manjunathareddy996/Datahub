{{ config(materialized='view') }}
-- FEED for the merged SAT_CLAIM_RESERVE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (RESERVE_HEAD). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__claim_reserve__clm_clmd_clmpay_payp_pv, stg2_mt__claim_reserve__clm_clmd_claim_reserve
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     CLAIM_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        RESERVE_HEAD,
        CURRENT_RESERVE_AMOUNT,
        INITIAL_RESERVE_AMOUNT,
        OUTSTANDING_RESERVE_AMOUNT,
        PAID_TO_DATE_AMOUNT,
        RESERVE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_reserve__clm_clmd_clmpay_payp_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        RESERVE_HEAD,
        CURRENT_RESERVE_AMOUNT,
        INITIAL_RESERVE_AMOUNT,
        OUTSTANDING_RESERVE_AMOUNT,
        PAID_TO_DATE_AMOUNT,
        RESERVE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_reserve__clm_clmd_claim_reserve') }}
    where CLAIM_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    RESERVE_HEAD,
    CURRENT_RESERVE_AMOUNT,
    INITIAL_RESERVE_AMOUNT,
    OUTSTANDING_RESERVE_AMOUNT,
    PAID_TO_DATE_AMOUNT,
    RESERVE_TYPE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by CLAIM_HKEY, SOURCE_SYSTEM, RESERVE_HEAD
    order by LOAD_DATETIME desc
) = 1
