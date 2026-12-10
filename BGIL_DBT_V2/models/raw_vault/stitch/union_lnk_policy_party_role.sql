{{ config(materialized='view') }}
-- FEED for the merged SAT_LNK_POLICY_PARTY_ROLE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ROLE_SEQUENCE, PARTY_ROLE_TYPE). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_op__lnk_policy_party_role__ocp_interested_parties, stg2_ot__lnk_policy_party_role__ba_trv_data_policy_dtls, stg2_ot__lnk_policy_party_role__bjaz_trv_loader_data, stg2_ot__lnk_policy_party_role__bjaz_trv_loader_data_2, stg2_ot__lnk_policy_party_role__bjaz_trv_loader_log_table
--       MAXIMUS = stg2_mt__lnk_policy_party_role__uwr_pol_ins_mbr, stg2_mt__lnk_policy_party_role__uwr_pol_ins_mbr_party_relation, stg2_mt__lnk_policy_party_role__uwr_pol_policy_relation, stg2_mt__lnk_policy_party_role__uwr_pol_prp, stg2_mt__lnk_policy_party_role__uwr_pol_prp_party_relation
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * POLICY_PARTY_SYSTEM_HKEY = hash(POLICY_PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     POLICY_PARTY_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        POLICY_PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_op__lnk_policy_party_role__ocp_interested_parties') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__lnk_policy_party_role__ba_trv_data_policy_dtls') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__lnk_policy_party_role__bjaz_trv_loader_data') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__lnk_policy_party_role__bjaz_trv_loader_data_2') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__lnk_policy_party_role__bjaz_trv_loader_log_table') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_policy_party_role__uwr_pol_ins_mbr') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_policy_party_role__uwr_pol_ins_mbr_party_relation') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_policy_party_role__uwr_pol_policy_relation') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_policy_party_role__uwr_pol_prp') }}
    where POLICY_PARTY_HKEY is not null
    union all
    select
        POLICY_PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ROLE_SEQUENCE,
        PARTY_ROLE_TYPE,
        PRIMARY_INDICATOR,
        ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_mt__lnk_policy_party_role__uwr_pol_prp_party_relation') }}
    where POLICY_PARTY_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['POLICY_PARTY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_PARTY_SYSTEM_HKEY') }},
    POLICY_PARTY_HKEY,
    SOURCE_SYSTEM,
    ROLE_SEQUENCE,
    PARTY_ROLE_TYPE,
    PRIMARY_INDICATOR,
    ATTRIBUTION_PERCENTAGE,
    ROLE_EFFECTIVE_DATE,
    ROLE_END_DATE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by POLICY_PARTY_HKEY, SOURCE_SYSTEM, ROLE_SEQUENCE, PARTY_ROLE_TYPE
    order by LOAD_DATETIME desc
) = 1
