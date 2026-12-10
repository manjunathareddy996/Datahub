{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_POLICY_PREMIUM_HEAD (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ADJUSTED_INDICATOR_CK, COVERAGE_REFERENCE_CK, PREMIUM_HEAD_CODE_CK, SECTION_CK). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_policy_premium_head__uwr_pol_ins_cov, stg2_mt__aug_policy_premium_head__uwr_pol_ins_rskp_sp_pv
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
        ADJUSTED_INDICATOR_CK,
        COVERAGE_REFERENCE_CK,
        PREMIUM_HEAD_CODE_CK,
        SECTION_CK,
        GROSS_HEAD_PREMIUM,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_policy_premium_head__uwr_pol_ins_cov') }}
    where POLICY_HKEY is not null
    union all
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADJUSTED_INDICATOR_CK,
        COVERAGE_REFERENCE_CK,
        PREMIUM_HEAD_CODE_CK,
        SECTION_CK,
        GROSS_HEAD_PREMIUM,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_policy_premium_head__uwr_pol_ins_rskp_sp_pv') }}
    where POLICY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    ADJUSTED_INDICATOR_CK,
    COVERAGE_REFERENCE_CK,
    PREMIUM_HEAD_CODE_CK,
    SECTION_CK,
    GROSS_HEAD_PREMIUM,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by POLICY_HKEY, SOURCE_SYSTEM, ADJUSTED_INDICATOR_CK, COVERAGE_REFERENCE_CK, PREMIUM_HEAD_CODE_CK, SECTION_CK
    order by LOAD_DATETIME desc
) = 1
