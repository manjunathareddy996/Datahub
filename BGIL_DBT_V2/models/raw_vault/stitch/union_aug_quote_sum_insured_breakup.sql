{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_QUOTE_SUM_INSURED_BREAKUP (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (SUM_INSURED_HEAD). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_quote_sum_insured_breakup__uwr_qpd_polp_msp_imsd_inp_pv__aug_sat_aug_quote_su
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     QUOTE_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        QUOTE_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        SUM_INSURED_HEAD,
        SUM_INSURED_AMOUNT,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_quote_sum_insured_breakup__uwr_qpd_polp_msp_imsd_inp_pv__aug_sat_aug_quote_su') }}
    where QUOTE_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['QUOTE_HKEY', 'SOURCE_SYSTEM'], alias='QUOTE_SYSTEM_HKEY') }},
    QUOTE_HKEY,
    SOURCE_SYSTEM,
    SUM_INSURED_HEAD,
    SUM_INSURED_AMOUNT,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by QUOTE_HKEY, SOURCE_SYSTEM, SUM_INSURED_HEAD
    order by LOAD_DATETIME desc
) = 1
