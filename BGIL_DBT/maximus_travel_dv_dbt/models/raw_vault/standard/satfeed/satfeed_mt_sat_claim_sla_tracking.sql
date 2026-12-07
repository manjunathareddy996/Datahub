{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_SLA_TRACKING (target track): unions 3 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 4 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_SLA_TRACKING to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        LAST_ACTION_DATE::timestamp_ntz as LAST_ACTION_DATE,
        null as CASE_MANAGEMENT_INDICATOR,
        null as LOSS_MANAGEMENT_CASE_STATUS,
        null as LOSS_MANAGEMENT_INTERIM_UPDATE,
        HASHDIFF_CLAIM_SLA_TRACKING as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as LAST_ACTION_DATE,
        CASE_MANAGEMENT_INDICATOR,
        LOSS_MANAGEMENT_CASE_STATUS,
        LOSS_MANAGEMENT_INTERIM_UPDATE,
        HASHDIFF_CLAIM_SLA_TRACKING as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_sla_tracking') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as LAST_ACTION_DATE,
        CASE_MANAGEMENT_INDICATOR,
        LOSS_MANAGEMENT_CASE_STATUS,
        LOSS_MANAGEMENT_INTERIM_UPDATE,
        HASHDIFF_CLAIM_SLA_TRACKING as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmrsk_rska_properties_pv__sat_aug_claim_sla_tracking') }}
    where CLAIM_HKEY is not null
