{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_ORG_UNIT_CONTACT (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (CONTACT_POINT_TYPE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_org_unit_contact__uwr_pol_off_oa_address_prop_pv__aug_sat_aug_org_unit_contac
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * ORG_UNIT_SYSTEM_HKEY = hash(ORG_UNIT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     ORG_UNIT_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        ORG_UNIT_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        CONTACT_POINT_TYPE,
        ALTERNATE_MOBILE_NUMBER,
        MOBILE_NUMBER,
        SOCIAL_MEDIA_HANDLE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_org_unit_contact__uwr_pol_off_oa_address_prop_pv__aug_sat_aug_org_unit_contac') }}
    where ORG_UNIT_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['ORG_UNIT_HKEY', 'SOURCE_SYSTEM'], alias='ORG_UNIT_SYSTEM_HKEY') }},
    ORG_UNIT_HKEY,
    SOURCE_SYSTEM,
    CONTACT_POINT_TYPE,
    ALTERNATE_MOBILE_NUMBER,
    MOBILE_NUMBER,
    SOCIAL_MEDIA_HANDLE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by ORG_UNIT_HKEY, SOURCE_SYSTEM, CONTACT_POINT_TYPE
    order by LOAD_DATETIME desc
) = 1
