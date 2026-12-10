{{ config(materialized='view') }}
-- FEED for the merged SAT_PARTY_DIGITAL_IDENTITY (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ACTIVE_SEQUENCE_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mp__party_digital_identity__pd_prop_msdp_pv__party_digital_identity, stg2_mp__party_digital_identity__pd_prop_sp_pv__party_digital_identity
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     PARTY_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        LOGIN_IDENTIFIER,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__party_digital_identity__pd_prop_msdp_pv__party_digital_identity') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        LOGIN_IDENTIFIER,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__party_digital_identity__pd_prop_sp_pv__party_digital_identity') }}
    where PARTY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    ACTIVE_SEQUENCE_NUMBER,
    LOGIN_IDENTIFIER,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by PARTY_HKEY, SOURCE_SYSTEM, ACTIVE_SEQUENCE_NUMBER
    order by LOAD_DATETIME desc
) = 1
