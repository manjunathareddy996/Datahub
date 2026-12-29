{{ config(materialized='view') }}
-- FEED for the merged SAT_CLAIM_PAYMENT_TRANCHE (multi-active, src_cdk = TRANCHE_NUMBER). Plain SQL: no custom macro, no watermark.
-- STITCH per payment, not a union. The three Maximus sources describe the SAME payment and fill different columns:
--     p  = stg2_mt__claim_payment_tranche__clm_clmd_clmpay                       CLAIM_PAYMENT row (main): net amount, approval
--          reference, payment type, status, payable indicator, reserve head, mode, due date, remarks
--     pv = stg2_mt__claim_payment_tranche__clm_clmd_clmpay_payp_pv               its PAYMENTPROPERTY pivot row: gross / interest
--          amount, AOL mode, cashless type, damage type, authorisation date, section; TransactionId and Reference Bill No
--     r  = stg2_mt__claim_payment_tranche__clm_clmd_clmrsk_rska_msp_msd_prop_pv  the claim-risk billing row of the same bill:
--          interim/final, hold flag and reason, payment date, narration, references, FDR, release confirmed
--   The old union kept only the latest row per (claim, tranche), so with the tranche blank (CLAIMPAYMENTID is NULL on every
--   CLAIM_PAYMENT row) two of the three sources' columns were thrown away.
--   * Joins, all in the payments CTE (full outer joins, so no source row is lost):
--            p -> pv on PAYMENT_RECORD_HASH (pivot PARENT_RECORD_HASH = payment RECORD_HASH, one pivot row per payment);
--            -> r on (CLAIM_HKEY, BILL_NO) (pivot Reference Bill No = risk billing Bill No.).
--     A bill can carry two payments (e.g. a rejected one and its re-payment); both then get that bill's risk columns.
--     Risk billing rows that match no payment come through the full join as their own row.
--   * Columns: first non-null in the order p, pv, r (p is the main table).
--   * TRANCHE_NUMBER = risk billing PAYMENT_ID, else TransactionId, else Reference Bill No / Bill No., else the payment
--     row's RECORD_HASH. Unique per (claim, tranche): ties keep the latest row.
--   * HASHDIFF is computed here over TRANCHE_NUMBER + payload, because the row is built from up to three sources.
--   * SOURCE_SYSTEM = 'MAXIMUS' (src_source); CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM) is the sat key.
--   * LOAD_DATETIME is the ACTIVE-SET time (latest SOURCE_LOAD_DATETIME of the key): ma_sat compares the set at one time.
--     SOURCE_LOAD_DATETIME = the latest time of the sources that built the row (not in the HASHDIFF).
{%- set payload = [
    'APPROVAL_REFERENCE', 'FINAL_INDICATOR', 'GROSS_AMOUNT', 'HOLD_INDICATOR', 'HOLD_REASON', 'NET_AMOUNT',
    'PAYMENT_DATE', 'PAYMENT_MODE', 'PAYMENT_TYPE', 'STATUS', 'AOL_MODE_CODE', 'CASHLESS_CLAIM_TYPE',
    'DAMAGE_TYPE_CODE', 'FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME', 'FIXED_DEPOSIT_RECEIPT_TENURE', 'INTEREST_AMOUNT',
    'PAYABLE_INDICATOR', 'PAYMENT_AUTHORISATION_DATE', 'PAYMENT_DUE_DATE', 'PAYMENT_NARRATION',
    'PAYMENT_REFERENCE_NUMBER', 'PAYMENT_RELEASE_CONFIRMED_INDICATOR', 'PAYMENT_REMARKS', 'POLICY_SECTION_CODE',
    'PORTAL_PAYMENT_REFERENCE_NUMBER', 'RESERVE_HEAD_CODE'
] %}
with p as (
    select * from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmpay') }}
    where CLAIM_HKEY is not null
    qualify row_number() over (partition by CLAIM_HKEY, coalesce(to_varchar(PAYMENT_RECORD_HASH), '') order by LOAD_DATETIME desc) = 1
),
pv as (
    select * from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmpay_payp_pv') }}
    where CLAIM_HKEY is not null
    qualify row_number() over (partition by CLAIM_HKEY, coalesce(to_varchar(PAYMENT_RECORD_HASH), '') order by LOAD_DATETIME desc) = 1
),
r as (
    select * from {{ ref('stg2_mt__claim_payment_tranche__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
    qualify row_number() over (
        partition by CLAIM_HKEY, coalesce(BILL_NO, nullif(TRANCHE_NUMBER, ''), '') order by LOAD_DATETIME desc
    ) = 1
),
payments as (
    -- one row per payment: CLAIM_PAYMENT row, its pivot row and its risk billing row (full joins: no side is dropped)
    select
        coalesce(p.CLAIM_HKEY, pv.CLAIM_HKEY, r.CLAIM_HKEY) as CLAIM_HKEY,
        coalesce(nullif(r.TRANCHE_NUMBER, ''), nullif(pv.TRANSACTION_ID, ''), nullif(pv.BILL_NO, ''), nullif(r.BILL_NO, ''),
                 nullif(to_varchar(p.PAYMENT_RECORD_HASH), ''), nullif(to_varchar(pv.PAYMENT_RECORD_HASH), '')) as TRANCHE_NUMBER,
        {%- for c in payload %}
        coalesce(p.{{ c }}, pv.{{ c }}, r.{{ c }}) as {{ c }},
        {%- endfor %}
        greatest_ignore_nulls(p.LOAD_DATETIME, pv.LOAD_DATETIME, r.LOAD_DATETIME) as SOURCE_LOAD_DATETIME
    from p
    full outer join pv
      on pv.CLAIM_HKEY = p.CLAIM_HKEY
     and pv.PAYMENT_RECORD_HASH = p.PAYMENT_RECORD_HASH
    full outer join r
      on r.CLAIM_HKEY = coalesce(p.CLAIM_HKEY, pv.CLAIM_HKEY)
     and r.BILL_NO = pv.BILL_NO
),
one_per_tranche as (
    select * from payments
    where TRANCHE_NUMBER is not null
    qualify row_number() over (partition by CLAIM_HKEY, TRANCHE_NUMBER order by SOURCE_LOAD_DATETIME desc) = 1
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    TRANCHE_NUMBER,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=['TRANCHE_NUMBER'] + payload, alias='HASHDIFF', is_hashdiff=true) }},
    max(SOURCE_LOAD_DATETIME) over (partition by CLAIM_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from (select *, 'MAXIMUS' as SOURCE_SYSTEM from one_per_tranche)
