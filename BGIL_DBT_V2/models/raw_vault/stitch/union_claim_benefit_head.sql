{{ config(materialized='view') }}
-- FEED for the merged SAT_CLAIM_BENEFIT_HEAD (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (BENEFIT_HEAD_CODE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__claim_benefit_head__clm_clmd_clma_msp_msd_prop_pv, stg2_mt__claim_benefit_head__clm_clmd_clmap_pv, stg2_mt__claim_benefit_head__clm_clmd_clmcov_msd_prop_pv, stg2_mt__claim_benefit_head__clm_clmd_clmrsk_rska_properties_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     CLAIM_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        BENEFIT_HEAD_CODE,
        APPROVED_AMOUNT,
        CLAIMED_AMOUNT,
        DEDUCTION_AMOUNT,
        DEDUCTION_REASON,
        HEAD_DESCRIPTION,
        SUB_LIMIT_APPLIED,
        AMOUNT_IN_EXCESS_OF_SUM_INSURED,
        BENEFIT_LIMIT_AMOUNT_USD,
        CLAIMED_AMOUNT_BREAKUP,
        COVER_SUM_INSURED_AMOUNT,
        COVER_SUM_INSURED_CURRENCY,
        DEDUCTIBLE_AMOUNT,
        DEDUCTIBLE_COMMENT,
        DEDUCTIBLE_WAIVED_INDICATOR,
        DEDUCTION_AMOUNT_BREAKUP,
        EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR,
        HEAD_LINE_PARTICULARS,
        HEAD_SUM_INSURED_AMOUNT,
        PANDEMIC_COVER_APPLICABLE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_REMARKS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_benefit_head__clm_clmd_clma_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        BENEFIT_HEAD_CODE,
        APPROVED_AMOUNT,
        CLAIMED_AMOUNT,
        DEDUCTION_AMOUNT,
        DEDUCTION_REASON,
        HEAD_DESCRIPTION,
        SUB_LIMIT_APPLIED,
        AMOUNT_IN_EXCESS_OF_SUM_INSURED,
        BENEFIT_LIMIT_AMOUNT_USD,
        CLAIMED_AMOUNT_BREAKUP,
        COVER_SUM_INSURED_AMOUNT,
        COVER_SUM_INSURED_CURRENCY,
        DEDUCTIBLE_AMOUNT,
        DEDUCTIBLE_COMMENT,
        DEDUCTIBLE_WAIVED_INDICATOR,
        DEDUCTION_AMOUNT_BREAKUP,
        EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR,
        HEAD_LINE_PARTICULARS,
        HEAD_SUM_INSURED_AMOUNT,
        PANDEMIC_COVER_APPLICABLE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_REMARKS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_benefit_head__clm_clmd_clmap_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        BENEFIT_HEAD_CODE,
        APPROVED_AMOUNT,
        CLAIMED_AMOUNT,
        DEDUCTION_AMOUNT,
        DEDUCTION_REASON,
        HEAD_DESCRIPTION,
        SUB_LIMIT_APPLIED,
        AMOUNT_IN_EXCESS_OF_SUM_INSURED,
        BENEFIT_LIMIT_AMOUNT_USD,
        CLAIMED_AMOUNT_BREAKUP,
        COVER_SUM_INSURED_AMOUNT,
        COVER_SUM_INSURED_CURRENCY,
        DEDUCTIBLE_AMOUNT,
        DEDUCTIBLE_COMMENT,
        DEDUCTIBLE_WAIVED_INDICATOR,
        DEDUCTION_AMOUNT_BREAKUP,
        EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR,
        HEAD_LINE_PARTICULARS,
        HEAD_SUM_INSURED_AMOUNT,
        PANDEMIC_COVER_APPLICABLE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_REMARKS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_benefit_head__clm_clmd_clmcov_msd_prop_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        BENEFIT_HEAD_CODE,
        APPROVED_AMOUNT,
        CLAIMED_AMOUNT,
        DEDUCTION_AMOUNT,
        DEDUCTION_REASON,
        HEAD_DESCRIPTION,
        SUB_LIMIT_APPLIED,
        AMOUNT_IN_EXCESS_OF_SUM_INSURED,
        BENEFIT_LIMIT_AMOUNT_USD,
        CLAIMED_AMOUNT_BREAKUP,
        COVER_SUM_INSURED_AMOUNT,
        COVER_SUM_INSURED_CURRENCY,
        DEDUCTIBLE_AMOUNT,
        DEDUCTIBLE_COMMENT,
        DEDUCTIBLE_WAIVED_INDICATOR,
        DEDUCTION_AMOUNT_BREAKUP,
        EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR,
        HEAD_LINE_PARTICULARS,
        HEAD_SUM_INSURED_AMOUNT,
        PANDEMIC_COVER_APPLICABLE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR,
        SUM_INSURED_VALIDATION_OVERRIDE_REMARKS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_benefit_head__clm_clmd_clmrsk_rska_properties_pv') }}
    where CLAIM_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by CLAIM_HKEY, SOURCE_SYSTEM, BENEFIT_HEAD_CODE
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    BENEFIT_HEAD_CODE,
    APPROVED_AMOUNT,
    CLAIMED_AMOUNT,
    DEDUCTION_AMOUNT,
    DEDUCTION_REASON,
    HEAD_DESCRIPTION,
    SUB_LIMIT_APPLIED,
    AMOUNT_IN_EXCESS_OF_SUM_INSURED,
    BENEFIT_LIMIT_AMOUNT_USD,
    CLAIMED_AMOUNT_BREAKUP,
    COVER_SUM_INSURED_AMOUNT,
    COVER_SUM_INSURED_CURRENCY,
    DEDUCTIBLE_AMOUNT,
    DEDUCTIBLE_COMMENT,
    DEDUCTIBLE_WAIVED_INDICATOR,
    DEDUCTION_AMOUNT_BREAKUP,
    EXTENSION_OR_CLAUSE_APPLICABLE_INDICATOR,
    HEAD_LINE_PARTICULARS,
    HEAD_SUM_INSURED_AMOUNT,
    PANDEMIC_COVER_APPLICABLE_INDICATOR,
    SUM_INSURED_VALIDATION_OVERRIDE_INDICATOR,
    SUM_INSURED_VALIDATION_OVERRIDE_REMARKS,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by CLAIM_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
