{{ config(materialized='view') }}
-- FEED for the merged SAT_PARTY_CONTACT_ADDRESS_LINK (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ADDRESS_USAGE_TYPE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_op__party_contact_address_link__bjaz_cp_address_link, stg2_op__party_contact_address_link__bjaz_t_ckyc_personal_dtls, stg2_op__party_contact_address_link__bjaz_t_ckyc_personal_dtls_2
--       MAXIMUS = stg2_mp__party_contact_address_link__pd_prop_sp_pv__party_contact_address_link, stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pa, stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pa_address_prop_pv, stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pp_sp_pv, stg2_mt__party_contact_address_link__uwr_pol_prp_pa, stg2_mt__party_contact_address_link__uwr_pol_prp_pa_address_prop_pv, stg2_mt__party_contact_address_link__uwr_pol_prp_pp_sp_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * PARTY_LOCATION_SYSTEM_HKEY = hash(PARTY_LOCATION_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     PARTY_LOCATION_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
    select
        PARTY_LOCATION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_contact_address_link__bjaz_cp_address_link') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_contact_address_link__bjaz_t_ckyc_personal_dtls') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_contact_address_link__bjaz_t_ckyc_personal_dtls_2') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__party_contact_address_link__pd_prop_sp_pv__party_contact_address_link') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pa') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pa_address_prop_pv') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_ins_mbr_pp_sp_pv') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_prp_pa') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_prp_pa_address_prop_pv') }}
    where PARTY_LOCATION_HKEY is not null
    union all
    select
        PARTY_LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS_USAGE_TYPE,
        PRIMARY_ADDRESS_INDICATOR,
        ADDRESSUSAGETYPE,
        ADDRESS_PROOF_TYPE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_contact_address_link__uwr_pol_prp_pp_sp_pv') }}
    where PARTY_LOCATION_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by PARTY_LOCATION_HKEY, SOURCE_SYSTEM, ADDRESS_USAGE_TYPE
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_LOCATION_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_LOCATION_SYSTEM_HKEY') }},
    PARTY_LOCATION_HKEY,
    SOURCE_SYSTEM,
    ADDRESS_USAGE_TYPE,
    PRIMARY_ADDRESS_INDICATOR,
    ADDRESSUSAGETYPE,
    ADDRESS_PROOF_TYPE,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by PARTY_LOCATION_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
