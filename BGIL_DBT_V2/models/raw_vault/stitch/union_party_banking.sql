{{ config(materialized='view') }}
-- FEED for the merged SAT_PARTY_BANKING (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ACCOUNT_NUMBER_MASKED). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_op__party_banking__azbj_partner_extn, stg2_op__party_banking__bjaz_clm_supp_extn, stg2_op__party_banking__bjaz_ctngy_pa_mem_dtls, stg2_op__party_banking__bjaz_hm_member_dtls
--       MAXIMUS = stg2_mp__party_banking__pd_prop_msdp_pv, stg2_mp__party_banking__pd_prop_sp_pv, stg2_mt__party_banking__clm_clmd_clmap_pv, stg2_mt__party_banking__uwr_pol_ins_mbr_pp_msp_msd_prop_pv, stg2_mt__party_banking__uwr_pol_prp_pp_msp_msd_prop_pv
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
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_banking__azbj_partner_extn') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_banking__bjaz_clm_supp_extn') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_banking__bjaz_ctngy_pa_mem_dtls') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__party_banking__bjaz_hm_member_dtls') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__party_banking__pd_prop_msdp_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mp__party_banking__pd_prop_sp_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_banking__clm_clmd_clmap_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_banking__uwr_pol_ins_mbr_pp_msp_msd_prop_pv') }}
    where PARTY_HKEY is not null
    union all
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ACCOUNT_NUMBER_MASKED,
        BANK_CODE,
        BANK_NAME,
        IFSC_CODE,
        MICR_CODE,
        ACCOUNT_HOLDER_NAME,
        ACCOUNT_TYPE,
        BRANCH_NAME,
        PENNYDROPVERIFIEDINDICATOR,
        PRIMARYACCOUNTINDICATOR,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__party_banking__uwr_pol_prp_pp_msp_msd_prop_pv') }}
    where PARTY_HKEY is not null
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by PARTY_HKEY, SOURCE_SYSTEM, ACCOUNT_NUMBER_MASKED
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    ACCOUNT_NUMBER_MASKED,
    BANK_CODE,
    BANK_NAME,
    IFSC_CODE,
    MICR_CODE,
    ACCOUNT_HOLDER_NAME,
    ACCOUNT_TYPE,
    BRANCH_NAME,
    PENNYDROPVERIFIEDINDICATOR,
    PRIMARYACCOUNTINDICATOR,
    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from latest_per_cdk
