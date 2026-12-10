{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_PARTY_LEGAL_PANEL_ROLE_LINE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (PANELROLECODE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mp__aug_party_legal_panel_role_line__unpivot_aug_mp__pd_prop_sp_pv__party_legal_panel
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
        PANELROLECODE,
        ACADEMICQUALIFICATION,
        BARASSOCIATIONNAME,
        BARENROLMENTNUMBER,
        COVEREDCOURTLOC,
        LAWYERTYPE,
        MARRIAGEANNIVERSARYDATE,
        MOUSTATUS,
        NOOFBRIEFS,
        NOOFCOMPANIES,
        NOOFCONSUMER,
        NOOFJUNIOR,
        NOOFMACT,
        NOOFWC,
        SERVICINGINSUREROFFICEADDRESS,
        YEARSOFPRACTICE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__aug_party_legal_panel_role_line__unpivot_aug_mp__pd_prop_sp_pv__party_legal_panel') }}
    where PARTY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    PANELROLECODE,
    ACADEMICQUALIFICATION,
    BARASSOCIATIONNAME,
    BARENROLMENTNUMBER,
    COVEREDCOURTLOC,
    LAWYERTYPE,
    MARRIAGEANNIVERSARYDATE,
    MOUSTATUS,
    NOOFBRIEFS,
    NOOFCOMPANIES,
    NOOFCONSUMER,
    NOOFJUNIOR,
    NOOFMACT,
    NOOFWC,
    SERVICINGINSUREROFFICEADDRESS,
    YEARSOFPRACTICE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by PARTY_HKEY, SOURCE_SYSTEM, PANELROLECODE
    order by LOAD_DATETIME desc
) = 1
