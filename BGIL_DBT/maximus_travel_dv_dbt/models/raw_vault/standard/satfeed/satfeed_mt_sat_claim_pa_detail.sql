{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_PA_DETAIL (target track): unions 2 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 6 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_PA_DETAIL to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        DISABILITY_PERCENTAGE as DISABILITY_PERCENTAGE,
        DISABILITY_TYPE as DISABILITY_TYPE,
        DEATH_INDICATOR as DEATH_INDICATOR,
        DEATH_OR_HOSPITALISATION_INDICATOR as DEATH_OR_HOSPITALISATION_INDICATOR,
        DEATH_OR_PERMANENT_TOTAL_DISABLEMENT_INDICATOR as DEATH_OR_PERMANENT_TOTAL_DISABLEMENT_INDICATOR,
        DECEASED_INSURED_WITH_INSURER_INDICATOR as DECEASED_INSURED_WITH_INSURER_INDICATOR,
        HASHDIFF_CLAIM_PA_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_rska_properties_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as DISABILITY_PERCENTAGE,
        null as DISABILITY_TYPE,
        DEATH_INDICATOR,
        DEATH_OR_HOSPITALISATION_INDICATOR,
        DEATH_OR_PERMANENT_TOTAL_DISABLEMENT_INDICATOR,
        DECEASED_INSURED_WITH_INSURER_INDICATOR,
        HASHDIFF_CLAIM_PA_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_pa_detail') }}
    where CLAIM_HKEY is not null
