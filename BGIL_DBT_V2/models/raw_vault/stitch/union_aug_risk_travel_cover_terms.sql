{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_RISK_TRAVEL_COVER_TERMS (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (SUB_COVER_CODE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_risk_travel_cover_terms__uwr_pol_ins_rskp_msp_msd_prop_pv__aug_sat_aug_risk_t, stg2_mt__aug_risk_travel_cover_terms__uwr_qpd_rskl_msp_imsd_inp_pv__aug_sat_aug_risk_trave
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * RISK_OBJECT_SYSTEM_HKEY = hash(RISK_OBJECT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     RISK_OBJECT_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        RISK_OBJECT_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        SUB_COVER_CODE,
        ACE_COVER_DURATION,
        ACE_SUM_INSURED,
        SUB_COVER_SUM_INSURED,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_risk_travel_cover_terms__uwr_pol_ins_rskp_msp_msd_prop_pv__aug_sat_aug_risk_t') }}
    where RISK_OBJECT_HKEY is not null
    union all
    select
        RISK_OBJECT_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        SUB_COVER_CODE,
        ACE_COVER_DURATION,
        ACE_SUM_INSURED,
        SUB_COVER_SUM_INSURED,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_risk_travel_cover_terms__uwr_qpd_rskl_msp_imsd_inp_pv__aug_sat_aug_risk_trave') }}
    where RISK_OBJECT_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['RISK_OBJECT_HKEY', 'SOURCE_SYSTEM'], alias='RISK_OBJECT_SYSTEM_HKEY') }},
    RISK_OBJECT_HKEY,
    SOURCE_SYSTEM,
    SUB_COVER_CODE,
    ACE_COVER_DURATION,
    ACE_SUM_INSURED,
    SUB_COVER_SUM_INSURED,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM, SUB_COVER_CODE
    order by LOAD_DATETIME desc
) = 1
