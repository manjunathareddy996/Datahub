{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_CLAIM_DOCUMENT_REMINDER (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (REMINDER_SEQUENCE, REQUIREMENT_TYPE_NAME). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_claim_document_reminder__clm_clmd_clmcov_msd_prop_pv__aug_sat_aug_claim_docum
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
        REMINDER_SEQUENCE,
        REQUIREMENT_TYPE_NAME,
        REMINDER_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_claim_document_reminder__clm_clmd_clmcov_msd_prop_pv__aug_sat_aug_claim_docum') }}
    where CLAIM_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    REMINDER_SEQUENCE,
    REQUIREMENT_TYPE_NAME,
    REMINDER_DATE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by CLAIM_HKEY, SOURCE_SYSTEM, REMINDER_SEQUENCE, REQUIREMENT_TYPE_NAME
    order by LOAD_DATETIME desc
) = 1
