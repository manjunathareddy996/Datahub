{{ config(materialized='view') }}
-- FEED for the merged SAT_CLAIM_PROVIDER_BILLING (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (BILL_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__claim_provider_billing__clm_clmd_clmpay_payp_pv, stg2_mt__claim_provider_billing__clm_clmd_clmrsk_rska_msp_msd_prop_pv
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
        BILL_NUMBER,
        APPROVED_AMOUNT,
        BILLED_AMOUNT,
        BILL_STATUS_TYPE,
        DISALLOWANCE_REASON,
        DISALLOWED_AMOUNT,
        ADMISSIBLE_AMOUNT_IN_INR,
        APPLICABLE_TERM_END_DATE,
        APPLICABLE_TERM_START_DATE,
        ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT,
        BALANCE_SUM_INSURED_AMOUNT,
        BILLED_AMOUNT_IN_BILL_CURRENCY,
        BILL_AMOUNT_BREAKUP,
        BILL_CURRENCY_CODE,
        BILL_DISCOUNT_AMOUNT,
        BILL_LINE_PARTICULARS,
        BILL_PAYABLE_REASON,
        DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY,
        DISALLOWANCE_BREAKUP,
        EXCHANGE_RATE_APPLICABLE_DATE,
        EXCHANGE_RATE_TO_INR,
        EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY,
        FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY,
        FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY,
        NON_ADMISSIBLE_AMOUNT,
        NON_ADMISSIBLE_REMARKS,
        PROVIDER_FACILITY_NAME,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_provider_billing__clm_clmd_clmpay_payp_pv') }}
    where CLAIM_HKEY is not null
    union all
    select
        CLAIM_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        BILL_NUMBER,
        APPROVED_AMOUNT,
        BILLED_AMOUNT,
        BILL_STATUS_TYPE,
        DISALLOWANCE_REASON,
        DISALLOWED_AMOUNT,
        ADMISSIBLE_AMOUNT_IN_INR,
        APPLICABLE_TERM_END_DATE,
        APPLICABLE_TERM_START_DATE,
        ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT,
        BALANCE_SUM_INSURED_AMOUNT,
        BILLED_AMOUNT_IN_BILL_CURRENCY,
        BILL_AMOUNT_BREAKUP,
        BILL_CURRENCY_CODE,
        BILL_DISCOUNT_AMOUNT,
        BILL_LINE_PARTICULARS,
        BILL_PAYABLE_REASON,
        DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY,
        DISALLOWANCE_BREAKUP,
        EXCHANGE_RATE_APPLICABLE_DATE,
        EXCHANGE_RATE_TO_INR,
        EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY,
        FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY,
        FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY,
        NON_ADMISSIBLE_AMOUNT,
        NON_ADMISSIBLE_REMARKS,
        PROVIDER_FACILITY_NAME,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__claim_provider_billing__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    BILL_NUMBER,
    APPROVED_AMOUNT,
    BILLED_AMOUNT,
    BILL_STATUS_TYPE,
    DISALLOWANCE_REASON,
    DISALLOWED_AMOUNT,
    ADMISSIBLE_AMOUNT_IN_INR,
    APPLICABLE_TERM_END_DATE,
    APPLICABLE_TERM_START_DATE,
    ASSISTANCE_COMPANY_REPRICING_DISCOUNT_AMOUNT,
    BALANCE_SUM_INSURED_AMOUNT,
    BILLED_AMOUNT_IN_BILL_CURRENCY,
    BILL_AMOUNT_BREAKUP,
    BILL_CURRENCY_CODE,
    BILL_DISCOUNT_AMOUNT,
    BILL_LINE_PARTICULARS,
    BILL_PAYABLE_REASON,
    DEDUCTION_AMOUNT_IN_SUM_INSURED_CURRENCY,
    DISALLOWANCE_BREAKUP,
    EXCHANGE_RATE_APPLICABLE_DATE,
    EXCHANGE_RATE_TO_INR,
    EXCHANGE_RATE_TO_POLICY_SUM_INSURED_CURRENCY,
    FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY,
    FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SUM_INSURED_CURRENCY,
    NON_ADMISSIBLE_AMOUNT,
    NON_ADMISSIBLE_REMARKS,
    PROVIDER_FACILITY_NAME,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by CLAIM_HKEY, SOURCE_SYSTEM, BILL_NUMBER
    order by LOAD_DATETIME desc
) = 1
