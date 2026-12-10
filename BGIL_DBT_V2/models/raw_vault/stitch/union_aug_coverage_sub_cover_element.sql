{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_COVERAGE_SUB_COVER_ELEMENT (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (SUB_COVER_CODE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_coverage_sub_cover_element__uwr_pol_ins_cov_covp_msp_msd_prop_pv__aug_sat_aug
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * COVERAGE_SYSTEM_HKEY = hash(COVERAGE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     COVERAGE_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        COVERAGE_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        SUB_COVER_CODE,
        SUB_COVER_APPLICABILITY,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_coverage_sub_cover_element__uwr_pol_ins_cov_covp_msp_msd_prop_pv__aug_sat_aug') }}
    where COVERAGE_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['COVERAGE_HKEY', 'SOURCE_SYSTEM'], alias='COVERAGE_SYSTEM_HKEY') }},
    COVERAGE_HKEY,
    SOURCE_SYSTEM,
    SUB_COVER_CODE,
    SUB_COVER_APPLICABILITY,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by COVERAGE_HKEY, SOURCE_SYSTEM, SUB_COVER_CODE
    order by LOAD_DATETIME desc
) = 1
