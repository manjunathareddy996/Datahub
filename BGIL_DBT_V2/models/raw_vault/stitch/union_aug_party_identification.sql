{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_PARTY_IDENTIFICATION (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (IDENTIFICATION_TYPE_CODE_CK). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_party_identification__clm_clmd_clmap_pv, stg2_mt__aug_party_identification__uwr_pol_ins_mbr_pp_msp_msd_prop_pv, stg2_mt__aug_party_identification__uwr_pol_ins_mbr_pp_sp_pv__aug_sat_aug_party_identificat, stg2_mt__aug_party_identification__uwr_pol_prp_pp_msp_msd_prop_pv, stg2_mt__aug_party_identification__uwr_pol_prp_pp_sp_pv__aug_sat_aug_party_identification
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
        'MAXIMUS' as SOURCE_SYSTEM,
        IDENTIFICATION_TYPE_CODE_CK,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_DETAILS_NARRATIVE,
        EIA_HELD_INDICATOR,
        EIA_LINKED_DATE,
        EIA_REQUIRED_INDICATOR,
        IDENTIFICATION_DETAILS_NARRATIVE,
        IDENTIFICATION_VERIFICATION_STATUS,
        NAME_AS_PER_IDENTIFICATION_DOCUMENT,
        OVD_CATEGORY_OTHER_DESCRIPTION,
        PAN_AADHAAR_LINKED_INDICATOR,
        PASSPORT_DETAIL_DESCRIPTION,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
        STATE_WISE_GSTIN_REGISTRATION_DETAILS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_party_identification__clm_clmd_clmap_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        IDENTIFICATION_TYPE_CODE_CK,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_DETAILS_NARRATIVE,
        EIA_HELD_INDICATOR,
        EIA_LINKED_DATE,
        EIA_REQUIRED_INDICATOR,
        IDENTIFICATION_DETAILS_NARRATIVE,
        IDENTIFICATION_VERIFICATION_STATUS,
        NAME_AS_PER_IDENTIFICATION_DOCUMENT,
        OVD_CATEGORY_OTHER_DESCRIPTION,
        PAN_AADHAAR_LINKED_INDICATOR,
        PASSPORT_DETAIL_DESCRIPTION,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
        STATE_WISE_GSTIN_REGISTRATION_DETAILS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_party_identification__uwr_pol_ins_mbr_pp_msp_msd_prop_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        IDENTIFICATION_TYPE_CODE_CK,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_DETAILS_NARRATIVE,
        EIA_HELD_INDICATOR,
        EIA_LINKED_DATE,
        EIA_REQUIRED_INDICATOR,
        IDENTIFICATION_DETAILS_NARRATIVE,
        IDENTIFICATION_VERIFICATION_STATUS,
        NAME_AS_PER_IDENTIFICATION_DOCUMENT,
        OVD_CATEGORY_OTHER_DESCRIPTION,
        PAN_AADHAAR_LINKED_INDICATOR,
        PASSPORT_DETAIL_DESCRIPTION,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
        STATE_WISE_GSTIN_REGISTRATION_DETAILS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_party_identification__uwr_pol_ins_mbr_pp_sp_pv__aug_sat_aug_party_identificat') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        IDENTIFICATION_TYPE_CODE_CK,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_DETAILS_NARRATIVE,
        EIA_HELD_INDICATOR,
        EIA_LINKED_DATE,
        EIA_REQUIRED_INDICATOR,
        IDENTIFICATION_DETAILS_NARRATIVE,
        IDENTIFICATION_VERIFICATION_STATUS,
        NAME_AS_PER_IDENTIFICATION_DOCUMENT,
        OVD_CATEGORY_OTHER_DESCRIPTION,
        PAN_AADHAAR_LINKED_INDICATOR,
        PASSPORT_DETAIL_DESCRIPTION,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
        STATE_WISE_GSTIN_REGISTRATION_DETAILS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_party_identification__uwr_pol_prp_pp_msp_msd_prop_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        IDENTIFICATION_TYPE_CODE_CK,
        EIA_CREDIT_REQUIRED_INDICATOR,
        EIA_DETAILS_NARRATIVE,
        EIA_HELD_INDICATOR,
        EIA_LINKED_DATE,
        EIA_REQUIRED_INDICATOR,
        IDENTIFICATION_DETAILS_NARRATIVE,
        IDENTIFICATION_VERIFICATION_STATUS,
        NAME_AS_PER_IDENTIFICATION_DOCUMENT,
        OVD_CATEGORY_OTHER_DESCRIPTION,
        PAN_AADHAAR_LINKED_INDICATOR,
        PASSPORT_DETAIL_DESCRIPTION,
        PASSPORT_FILE_NUMBER,
        PASSPORT_ISSUING_COUNTRY,
        PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
        STATE_WISE_GSTIN_REGISTRATION_DETAILS,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__aug_party_identification__uwr_pol_prp_pp_sp_pv__aug_sat_aug_party_identification') }}
    where PARTY_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by PARTY_HKEY, SOURCE_SYSTEM, IDENTIFICATION_TYPE_CODE_CK
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    IDENTIFICATION_TYPE_CODE_CK,
    EIA_CREDIT_REQUIRED_INDICATOR,
    EIA_DETAILS_NARRATIVE,
    EIA_HELD_INDICATOR,
    EIA_LINKED_DATE,
    EIA_REQUIRED_INDICATOR,
    IDENTIFICATION_DETAILS_NARRATIVE,
    IDENTIFICATION_VERIFICATION_STATUS,
    NAME_AS_PER_IDENTIFICATION_DOCUMENT,
    OVD_CATEGORY_OTHER_DESCRIPTION,
    PAN_AADHAAR_LINKED_INDICATOR,
    PASSPORT_DETAIL_DESCRIPTION,
    PASSPORT_FILE_NUMBER,
    PASSPORT_ISSUING_COUNTRY,
    PROOF_OF_ADDRESS_OTHER_DESCRIPTION,
    STATE_WISE_GSTIN_REGISTRATION_DETAILS,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
