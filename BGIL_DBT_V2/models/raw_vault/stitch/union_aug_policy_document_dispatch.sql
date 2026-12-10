{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_POLICY_DOCUMENT_DISPATCH (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (DISPATCH_SERIAL_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_policy_document_dispatch__uwr_pol_disp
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
        DISPATCH_SERIAL_NUMBER,
        COURIER_NAME,
        DELIVERY_MODE,
        DELIVERY_STATUS,
        DISPATCHED_DOCUMENT_TYPE,
        DISPATCH_DATE,
        DISPATCH_DESTINATION_TYPE,
        DISPATCH_PRIORITY,
        DISPATCH_REMARKS,
        PROOF_OF_DELIVERY_NUMBER,
        RECIPIENT_NAME,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_policy_document_dispatch__uwr_pol_disp') }}
    where POLICY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    DISPATCH_SERIAL_NUMBER,
    COURIER_NAME,
    DELIVERY_MODE,
    DELIVERY_STATUS,
    DISPATCHED_DOCUMENT_TYPE,
    DISPATCH_DATE,
    DISPATCH_DESTINATION_TYPE,
    DISPATCH_PRIORITY,
    DISPATCH_REMARKS,
    PROOF_OF_DELIVERY_NUMBER,
    RECIPIENT_NAME,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by POLICY_HKEY, SOURCE_SYSTEM, DISPATCH_SERIAL_NUMBER
    order by LOAD_DATETIME desc
) = 1
