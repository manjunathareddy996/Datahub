{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_ASSESSMENT_SUMMARY (target track): unions 3 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 11 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_ASSESSMENT_SUMMARY to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        NET_ASSESSED_AMOUNT as NET_ASSESSED_AMOUNT,
        ADVISORY_COMMITTEE_REFERRAL_INDICATOR as ADVISORY_COMMITTEE_REFERRAL_INDICATOR,
        AT_FAULT_PARTY_DESCRIPTION as AT_FAULT_PARTY_DESCRIPTION,
        LIVE_VIDEO_SURVEY_INDICATOR as LIVE_VIDEO_SURVEY_INDICATOR,
        NON_MEDICAL_ADMISSIBILITY_COMMENTS as NON_MEDICAL_ADMISSIBILITY_COMMENTS,
        NON_MEDICAL_ADMISSIBILITY_INDICATOR as NON_MEDICAL_ADMISSIBILITY_INDICATOR,
        SAVINGS_AMOUNT as SAVINGS_AMOUNT,
        SCRUTINY_STATUS as SCRUTINY_STATUS,
        SECTION_64VB_PREMIUM_REALISATION_STATUS as SECTION_64VB_PREMIUM_REALISATION_STATUS,
        SPOT_SURVEY_INDICATOR as SPOT_SURVEY_INDICATOR,
        SURVEY_REQUIRED_INDICATOR as SURVEY_REQUIRED_INDICATOR,
        HASHDIFF_CLAIM_ASSESSMENT_SUMMARY as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as NET_ASSESSED_AMOUNT,
        ADVISORY_COMMITTEE_REFERRAL_INDICATOR,
        AT_FAULT_PARTY_DESCRIPTION,
        LIVE_VIDEO_SURVEY_INDICATOR,
        NON_MEDICAL_ADMISSIBILITY_COMMENTS,
        NON_MEDICAL_ADMISSIBILITY_INDICATOR,
        SAVINGS_AMOUNT,
        SCRUTINY_STATUS,
        SECTION_64VB_PREMIUM_REALISATION_STATUS,
        SPOT_SURVEY_INDICATOR,
        SURVEY_REQUIRED_INDICATOR,
        HASHDIFF_CLAIM_ASSESSMENT_SUMMARY as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_assessment_summary') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as NET_ASSESSED_AMOUNT,
        ADVISORY_COMMITTEE_REFERRAL_INDICATOR,
        AT_FAULT_PARTY_DESCRIPTION,
        LIVE_VIDEO_SURVEY_INDICATOR,
        NON_MEDICAL_ADMISSIBILITY_COMMENTS,
        NON_MEDICAL_ADMISSIBILITY_INDICATOR,
        SAVINGS_AMOUNT,
        SCRUTINY_STATUS,
        SECTION_64VB_PREMIUM_REALISATION_STATUS,
        SPOT_SURVEY_INDICATOR,
        SURVEY_REQUIRED_INDICATOR,
        HASHDIFF_CLAIM_ASSESSMENT_SUMMARY as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd_clmrsk_rska_properties_pv__sat_aug_claim_assessment_summary') }}
    where CLAIM_HKEY is not null
