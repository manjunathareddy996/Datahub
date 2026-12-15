{{ config(materialized='view') }}
-- FEED for the merged SAT_POLICY_ENDORSEMENT (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ENDORSEMENT_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_op__policy_endorsement__bjaz_hm_member_dtls
--       MAXIMUS = stg2_mt__policy_endorsement__uwr_pol_endt, stg2_mt__policy_endorsement__uwr_pol_polp_sp_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     POLICY_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        POLICY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ENDORSEMENT_NUMBER,
        EFFECTIVE_DATE,
        ENDORSEMENT_APPROVAL_DATE,
        ENDORSEMENT_INVOICE_REFERENCE,
        ENDORSEMENT_REASON,
        ENDORSEMENT_REMARKS,
        ENDORSEMENT_TYPE,
        ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE,
        PREMIUM_IMPACT_AMOUNT,
        REVISED_SUM_INSURED_AMOUNT,
        SUM_INSURED_IMPACT_AMOUNT,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__policy_endorsement__bjaz_hm_member_dtls') }}
    where POLICY_HKEY is not null
    union all
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ENDORSEMENT_NUMBER,
        EFFECTIVE_DATE,
        ENDORSEMENT_APPROVAL_DATE,
        ENDORSEMENT_INVOICE_REFERENCE,
        ENDORSEMENT_REASON,
        ENDORSEMENT_REMARKS,
        ENDORSEMENT_TYPE,
        ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE,
        PREMIUM_IMPACT_AMOUNT,
        REVISED_SUM_INSURED_AMOUNT,
        SUM_INSURED_IMPACT_AMOUNT,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__policy_endorsement__uwr_pol_endt') }}
    where POLICY_HKEY is not null
    union all
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ENDORSEMENT_NUMBER,
        EFFECTIVE_DATE,
        ENDORSEMENT_APPROVAL_DATE,
        ENDORSEMENT_INVOICE_REFERENCE,
        ENDORSEMENT_REASON,
        ENDORSEMENT_REMARKS,
        ENDORSEMENT_TYPE,
        ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE,
        PREMIUM_IMPACT_AMOUNT,
        REVISED_SUM_INSURED_AMOUNT,
        SUM_INSURED_IMPACT_AMOUNT,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__policy_endorsement__uwr_pol_polp_sp_pv') }}
    where POLICY_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by POLICY_HKEY, SOURCE_SYSTEM, ENDORSEMENT_NUMBER
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    ENDORSEMENT_NUMBER,
    EFFECTIVE_DATE,
    ENDORSEMENT_APPROVAL_DATE,
    ENDORSEMENT_INVOICE_REFERENCE,
    ENDORSEMENT_REASON,
    ENDORSEMENT_REMARKS,
    ENDORSEMENT_TYPE,
    ENDORSEMENT_UNIQUE_IDENTIFICATION_CODE,
    PREMIUM_IMPACT_AMOUNT,
    REVISED_SUM_INSURED_AMOUNT,
    SUM_INSURED_IMPACT_AMOUNT,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by POLICY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
