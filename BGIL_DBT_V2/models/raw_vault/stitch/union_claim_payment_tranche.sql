{{ config(materialized='view') }}
-- FEED for the merged SAT_CLAIM_PAYMENT_TRANCHE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (TRANCHE_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__claim_payment_tranche__clm_clmd_clmpay, stg2_mt__claim_payment_tranche__clm_clmd_clmpay_payp_pv, stg2_mt__claim_payment_tranche__clm_clmd_clmrsk_rska_msp_msd_prop_pv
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
        TRANCHE_NUMBER,
        APPROVAL_REFERENCE,
        FINAL_INDICATOR,
        GROSS_AMOUNT,
        HOLD_INDICATOR,
        HOLD_REASON,
        NET_AMOUNT,
        PAYMENT_DATE,
        PAYMENT_MODE,
        PAYMENT_TYPE,
        STATUS,
        AOL_MODE_CODE,
        CASHLESS_CLAIM_TYPE,
        DAMAGE_TYPE_CODE,
        FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME,
        FIXED_DEPOSIT_RECEIPT_TENURE,
        INTEREST_AMOUNT,
        PAYABLE_INDICATOR,
        PAYMENT_AUTHORISATION_DATE,
        PAYMENT_DUE_DATE,
        PAYMENT_NARRATION,
        PAYMENT_REFERENCE_NUMBER,
        PAYMENT_RELEASE_CONFIRMED_INDICATOR,
        PAYMENT_REMARKS,
        POLICY_SECTION_CODE,
        PORTAL_PAYMENT_REFERENCE_NUMBER,
        RESERVE_HEAD_CODE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmpay') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        TRANCHE_NUMBER,
        APPROVAL_REFERENCE,
        FINAL_INDICATOR,
        GROSS_AMOUNT,
        HOLD_INDICATOR,
        HOLD_REASON,
        NET_AMOUNT,
        PAYMENT_DATE,
        PAYMENT_MODE,
        PAYMENT_TYPE,
        STATUS,
        AOL_MODE_CODE,
        CASHLESS_CLAIM_TYPE,
        DAMAGE_TYPE_CODE,
        FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME,
        FIXED_DEPOSIT_RECEIPT_TENURE,
        INTEREST_AMOUNT,
        PAYABLE_INDICATOR,
        PAYMENT_AUTHORISATION_DATE,
        PAYMENT_DUE_DATE,
        PAYMENT_NARRATION,
        PAYMENT_REFERENCE_NUMBER,
        PAYMENT_RELEASE_CONFIRMED_INDICATOR,
        PAYMENT_REMARKS,
        POLICY_SECTION_CODE,
        PORTAL_PAYMENT_REFERENCE_NUMBER,
        RESERVE_HEAD_CODE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmpay_payp_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        TRANCHE_NUMBER,
        APPROVAL_REFERENCE,
        FINAL_INDICATOR,
        GROSS_AMOUNT,
        HOLD_INDICATOR,
        HOLD_REASON,
        NET_AMOUNT,
        PAYMENT_DATE,
        PAYMENT_MODE,
        PAYMENT_TYPE,
        STATUS,
        AOL_MODE_CODE,
        CASHLESS_CLAIM_TYPE,
        DAMAGE_TYPE_CODE,
        FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME,
        FIXED_DEPOSIT_RECEIPT_TENURE,
        INTEREST_AMOUNT,
        PAYABLE_INDICATOR,
        PAYMENT_AUTHORISATION_DATE,
        PAYMENT_DUE_DATE,
        PAYMENT_NARRATION,
        PAYMENT_REFERENCE_NUMBER,
        PAYMENT_RELEASE_CONFIRMED_INDICATOR,
        PAYMENT_REMARKS,
        POLICY_SECTION_CODE,
        PORTAL_PAYMENT_REFERENCE_NUMBER,
        RESERVE_HEAD_CODE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    TRANCHE_NUMBER,
    APPROVAL_REFERENCE,
    FINAL_INDICATOR,
    GROSS_AMOUNT,
    HOLD_INDICATOR,
    HOLD_REASON,
    NET_AMOUNT,
    PAYMENT_DATE,
    PAYMENT_MODE,
    PAYMENT_TYPE,
    STATUS,
    AOL_MODE_CODE,
    CASHLESS_CLAIM_TYPE,
    DAMAGE_TYPE_CODE,
    FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME,
    FIXED_DEPOSIT_RECEIPT_TENURE,
    INTEREST_AMOUNT,
    PAYABLE_INDICATOR,
    PAYMENT_AUTHORISATION_DATE,
    PAYMENT_DUE_DATE,
    PAYMENT_NARRATION,
    PAYMENT_REFERENCE_NUMBER,
    PAYMENT_RELEASE_CONFIRMED_INDICATOR,
    PAYMENT_REMARKS,
    POLICY_SECTION_CODE,
    PORTAL_PAYMENT_REFERENCE_NUMBER,
    RESERVE_HEAD_CODE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by CLAIM_HKEY, SOURCE_SYSTEM, TRANCHE_NUMBER
    order by LOAD_DATETIME desc
) = 1
