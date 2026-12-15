{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_QUOTE_COVER_DETAIL (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (COVERAGE_REFERENCE, COVERAGE_SEQUENCE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_quote_cover_detail__uwr_qpd_rskl_rskc_rskc_prop_rl_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     QUOTE_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        QUOTE_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        COVERAGE_REFERENCE,
        COVERAGE_SEQUENCE,
        BENEFIT_UNIT_IN_HOURS,
        COVER_PERIOD,
        COVER_PREMIUM_AMOUNT,
        COVER_PREMIUM_AMOUNT_IN_BASE_CURRENCY,
        COVER_SUM_INSURED,
        COVER_SUM_INSURED_ACE_VARIANT,
        COVER_SUM_INSURED_FOR_ABROAD_IN_USD,
        COVER_SUM_INSURED_FOR_INDIA_IN_INR,
        PAYOUT_OPTION,
        PRIOR_COVER_PREMIUM_AMOUNT,
        SUB_LIMIT_DETAIL,
        SUM_INSURED_BREAK_UP_DETAIL,
        SUM_INSURED_PER_UNIT,
        TOTAL_COVER_SUM_INSURED,
        TRIP_DELAY_OPTION,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_quote_cover_detail__uwr_qpd_rskl_rskc_rskc_prop_rl_pv') }}
    where QUOTE_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by QUOTE_HKEY, SOURCE_SYSTEM, COVERAGE_REFERENCE, COVERAGE_SEQUENCE
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['QUOTE_HKEY', 'SOURCE_SYSTEM'], alias='QUOTE_SYSTEM_HKEY') }},
    QUOTE_HKEY,
    SOURCE_SYSTEM,
    COVERAGE_REFERENCE,
    COVERAGE_SEQUENCE,
    BENEFIT_UNIT_IN_HOURS,
    COVER_PERIOD,
    COVER_PREMIUM_AMOUNT,
    COVER_PREMIUM_AMOUNT_IN_BASE_CURRENCY,
    COVER_SUM_INSURED,
    COVER_SUM_INSURED_ACE_VARIANT,
    COVER_SUM_INSURED_FOR_ABROAD_IN_USD,
    COVER_SUM_INSURED_FOR_INDIA_IN_INR,
    PAYOUT_OPTION,
    PRIOR_COVER_PREMIUM_AMOUNT,
    SUB_LIMIT_DETAIL,
    SUM_INSURED_BREAK_UP_DETAIL,
    SUM_INSURED_PER_UNIT,
    TOTAL_COVER_SUM_INSURED,
    TRIP_DELAY_OPTION,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by QUOTE_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
