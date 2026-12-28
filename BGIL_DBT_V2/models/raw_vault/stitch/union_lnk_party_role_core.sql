-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{{ config(materialized='view') }}
-- FEED for the merged SAT_LNK_PARTY_ROLE_CORE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ROLE_CODE, ROLE_SEQUENCE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_op__lnk_party_role_core__bjaz_t_ckyc_rel_persion_dtls
--       MAXIMUS = stg2_mp__lnk_party_role_core__pd_prop_msdp_pv__lnk_party_role_core, stg2_mp__lnk_party_role_core__pd_prop_sp_pv__lnk_party_role_core, stg2_mp__lnk_party_role_core__pd_rel__lnk_party_role_core, stg2_mp__lnk_party_role_core__pd_relparty__lnk_party_role_core, stg2_mt__lnk_party_role_core__uwr_pol_ins_mbr_pp_sp_pv, stg2_mt__lnk_party_role_core__uwr_pol_prp_pp_sp_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     PARTY_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__lnk_party_role_core__bjaz_t_ckyc_rel_persion_dtls') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__lnk_party_role_core__pd_prop_msdp_pv__lnk_party_role_core') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__lnk_party_role_core__pd_prop_sp_pv__lnk_party_role_core') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__lnk_party_role_core__pd_rel__lnk_party_role_core') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__lnk_party_role_core__pd_relparty__lnk_party_role_core') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_party_role_core__uwr_pol_ins_mbr_pp_sp_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_CODE,
        ROLE_SEQUENCE,
        ROLESTATUS,
        ROLE_END_DATE,
        ROLE_START_DATE,
        ROLE_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_party_role_core__uwr_pol_prp_pp_sp_pv') }}
    where PARTY_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by PARTY_HKEY, SOURCE_SYSTEM, ROLE_CODE, ROLE_SEQUENCE
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    ROLE_CODE,
    ROLE_SEQUENCE,
    ROLESTATUS,
    {{ parse_ts('ROLE_END_DATE') }} as ROLE_END_DATE,
    {{ parse_ts('ROLE_START_DATE') }} as ROLE_START_DATE,
    ROLE_TYPE,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
