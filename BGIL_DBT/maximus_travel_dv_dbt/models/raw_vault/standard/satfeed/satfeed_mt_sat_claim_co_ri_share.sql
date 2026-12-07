{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_CO_RI_SHARE (target track): unions 3 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 4 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_CO_RI_SHARE to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        EXPENSE_SHARE_AMOUNT as EXPENSE_SHARE_AMOUNT,
        LEADER_INDICATOR as LEADER_INDICATOR,
        CO_INSURANCE_APPLICABLE_INDICATOR as CO_INSURANCE_APPLICABLE_INDICATOR,
        CO_INSURANCE_LOSS_RESERVE_AMOUNT as CO_INSURANCE_LOSS_RESERVE_AMOUNT,
        HASHDIFF_CLAIM_CO_RI_SHARE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        EXPENSE_SHARE_AMOUNT as EXPENSE_SHARE_AMOUNT,
        LEADER_INDICATOR as LEADER_INDICATOR,
        null as CO_INSURANCE_APPLICABLE_INDICATOR,
        null as CO_INSURANCE_LOSS_RESERVE_AMOUNT,
        HASHDIFF_CLAIM_CO_RI_SHARE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as EXPENSE_SHARE_AMOUNT,
        null as LEADER_INDICATOR,
        CO_INSURANCE_APPLICABLE_INDICATOR,
        CO_INSURANCE_LOSS_RESERVE_AMOUNT,
        HASHDIFF_CLAIM_CO_RI_SHARE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmrsk_rska_properties_pv__sat_aug_claim_co_ri_share') }}
    where CLAIM_HKEY is not null
