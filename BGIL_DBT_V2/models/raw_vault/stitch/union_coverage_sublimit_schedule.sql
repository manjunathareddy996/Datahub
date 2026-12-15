{{ config(materialized='view') }}
-- FEED for the merged SAT_COVERAGE_SUBLIMIT_SCHEDULE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ACTIVE_SEQUENCE_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__coverage_sublimit_schedule__uwr_pol_ins_cov_covp_msp_msd_prop_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * COVERAGE_SYSTEM_HKEY = hash(COVERAGE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     COVERAGE_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        COVERAGE_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        ITEM_DESCRIPTION,
        SUB_LIMIT_AMOUNT,
        SUB_LIMIT_ITEM,
        BENEFIT_AMOUNT,
        DELAY_THRESHOLD_EXCEEDED,
        DELAY_THRESHOLD_EXCEEDED_ACE_VARIANT,
        LIMIT_SUM_INSURED_AMOUNT,
        LOADING_ACE_VARIANT,
        MAIN_SUB_COVER_LOADING_ACE_VARIANT,
        MAIN_SUB_COVER_RATE_PER_TRIP_PER_MILLE,
        MAIN_SUB_COVER_SUM_INSURED_ACE_VARIANT,
        OFFICE_PREMIUM_RATE_PER_MILLE_PER_ANNUM,
        OFFICE_PREMIUM_RATE_PER_MILLE_PER_TRIP,
        RATE_PER_TRIP_PER_MILLE,
        RATING_SLAB_BAND,
        SUB_LIMIT_DEDUCTIBLE_AMOUNT,
        SUB_LIMIT_PERIOD,
        SUM_INSURED_ACE_VARIANT,
        TRIP_TYPE_FOR_INCONVENIENCE_COVER,
        TRIP_TYPE_FOR_TRIP_CALCULATION,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__coverage_sublimit_schedule__uwr_pol_ins_cov_covp_msp_msd_prop_pv') }}
    where COVERAGE_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by COVERAGE_HKEY, SOURCE_SYSTEM, ACTIVE_SEQUENCE_NUMBER
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['COVERAGE_HKEY', 'SOURCE_SYSTEM'], alias='COVERAGE_SYSTEM_HKEY') }},
    COVERAGE_HKEY,
    SOURCE_SYSTEM,
    ACTIVE_SEQUENCE_NUMBER,
    ITEM_DESCRIPTION,
    SUB_LIMIT_AMOUNT,
    SUB_LIMIT_ITEM,
    BENEFIT_AMOUNT,
    DELAY_THRESHOLD_EXCEEDED,
    DELAY_THRESHOLD_EXCEEDED_ACE_VARIANT,
    LIMIT_SUM_INSURED_AMOUNT,
    LOADING_ACE_VARIANT,
    MAIN_SUB_COVER_LOADING_ACE_VARIANT,
    MAIN_SUB_COVER_RATE_PER_TRIP_PER_MILLE,
    MAIN_SUB_COVER_SUM_INSURED_ACE_VARIANT,
    OFFICE_PREMIUM_RATE_PER_MILLE_PER_ANNUM,
    OFFICE_PREMIUM_RATE_PER_MILLE_PER_TRIP,
    RATE_PER_TRIP_PER_MILLE,
    RATING_SLAB_BAND,
    SUB_LIMIT_DEDUCTIBLE_AMOUNT,
    SUB_LIMIT_PERIOD,
    SUM_INSURED_ACE_VARIANT,
    TRIP_TYPE_FOR_INCONVENIENCE_COVER,
    TRIP_TYPE_FOR_TRIP_CALCULATION,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by COVERAGE_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
