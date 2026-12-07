{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_TRAVEL_DETAIL (target track): unions 4 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 21 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_TRAVEL_DETAIL to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        CLAIM_SUB_TYPE as CLAIM_SUB_TYPE,
        COUNTRY_OF_INCIDENT as COUNTRY_OF_INCIDENT,
        CURRENCY_OF_LOSS as CURRENCY_OF_LOSS,
        INCIDENT_DATE::timestamp_ntz as INCIDENT_DATE,
        LOSS_AMOUNT_FOREIGN as LOSS_AMOUNT_FOREIGN,
        LOSS_AMOUNT_INR as LOSS_AMOUNT_INR,
        null as ACCIDENTAL_INDICATOR,
        null as AFFECTED_ITEMS_DESCRIPTION,
        null as BAGGAGE_DELIVERY_DATE,
        null as BAGGAGE_DELIVERY_TIME,
        null as BENEFIT_DAYS_AVAILED,
        null as CLAIMED_EVENT_DURATION,
        null as CLAIM_LINE_INSURED_PERSON_RELATIONSHIP,
        null as INCIDENT_DESCRIPTION,
        null as INCIDENT_TIME,
        null as NUMBER_OF_BAGS_AFFECTED,
        null as PURPOSE_OF_VISIT,
        null as RELEASE_DATE,
        null as RELEASE_TIME,
        null as TRIP_DESTINATION_COUNTRY,
        null as WEATHER_CONDITION_AT_INCIDENT,
        HASHDIFF_CLAIM_TRAVEL_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CLAIM_SUB_TYPE as CLAIM_SUB_TYPE,
        COUNTRY_OF_INCIDENT as COUNTRY_OF_INCIDENT,
        CURRENCY_OF_LOSS as CURRENCY_OF_LOSS,
        INCIDENT_DATE::timestamp_ntz as INCIDENT_DATE,
        LOSS_AMOUNT_FOREIGN as LOSS_AMOUNT_FOREIGN,
        LOSS_AMOUNT_INR as LOSS_AMOUNT_INR,
        null as ACCIDENTAL_INDICATOR,
        null as AFFECTED_ITEMS_DESCRIPTION,
        null as BAGGAGE_DELIVERY_DATE,
        null as BAGGAGE_DELIVERY_TIME,
        null as BENEFIT_DAYS_AVAILED,
        null as CLAIMED_EVENT_DURATION,
        null as CLAIM_LINE_INSURED_PERSON_RELATIONSHIP,
        null as INCIDENT_DESCRIPTION,
        null as INCIDENT_TIME,
        null as NUMBER_OF_BAGS_AFFECTED,
        null as PURPOSE_OF_VISIT,
        null as RELEASE_DATE,
        null as RELEASE_TIME,
        null as TRIP_DESTINATION_COUNTRY,
        null as WEATHER_CONDITION_AT_INCIDENT,
        HASHDIFF_CLAIM_TRAVEL_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CLAIM_SUB_TYPE as CLAIM_SUB_TYPE,
        COUNTRY_OF_INCIDENT as COUNTRY_OF_INCIDENT,
        CURRENCY_OF_LOSS as CURRENCY_OF_LOSS,
        INCIDENT_DATE::timestamp_ntz as INCIDENT_DATE,
        LOSS_AMOUNT_FOREIGN as LOSS_AMOUNT_FOREIGN,
        LOSS_AMOUNT_INR as LOSS_AMOUNT_INR,
        ACCIDENTAL_INDICATOR as ACCIDENTAL_INDICATOR,
        AFFECTED_ITEMS_DESCRIPTION as AFFECTED_ITEMS_DESCRIPTION,
        BAGGAGE_DELIVERY_DATE as BAGGAGE_DELIVERY_DATE,
        BAGGAGE_DELIVERY_TIME as BAGGAGE_DELIVERY_TIME,
        BENEFIT_DAYS_AVAILED as BENEFIT_DAYS_AVAILED,
        CLAIMED_EVENT_DURATION as CLAIMED_EVENT_DURATION,
        CLAIM_LINE_INSURED_PERSON_RELATIONSHIP as CLAIM_LINE_INSURED_PERSON_RELATIONSHIP,
        INCIDENT_DESCRIPTION as INCIDENT_DESCRIPTION,
        INCIDENT_TIME as INCIDENT_TIME,
        NUMBER_OF_BAGS_AFFECTED as NUMBER_OF_BAGS_AFFECTED,
        PURPOSE_OF_VISIT as PURPOSE_OF_VISIT,
        RELEASE_DATE as RELEASE_DATE,
        RELEASE_TIME as RELEASE_TIME,
        TRIP_DESTINATION_COUNTRY as TRIP_DESTINATION_COUNTRY,
        WEATHER_CONDITION_AT_INCIDENT as WEATHER_CONDITION_AT_INCIDENT,
        HASHDIFF_CLAIM_TRAVEL_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_rska_properties_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        null as CLAIM_SUB_TYPE,
        null as COUNTRY_OF_INCIDENT,
        null as CURRENCY_OF_LOSS,
        null as INCIDENT_DATE,
        null as LOSS_AMOUNT_FOREIGN,
        null as LOSS_AMOUNT_INR,
        ACCIDENTAL_INDICATOR,
        AFFECTED_ITEMS_DESCRIPTION,
        BAGGAGE_DELIVERY_DATE::timestamp_ntz as BAGGAGE_DELIVERY_DATE,
        BAGGAGE_DELIVERY_TIME,
        BENEFIT_DAYS_AVAILED,
        CLAIMED_EVENT_DURATION,
        CLAIM_LINE_INSURED_PERSON_RELATIONSHIP,
        INCIDENT_DESCRIPTION,
        INCIDENT_TIME,
        NUMBER_OF_BAGS_AFFECTED,
        PURPOSE_OF_VISIT,
        RELEASE_DATE::timestamp_ntz as RELEASE_DATE,
        RELEASE_TIME,
        TRIP_DESTINATION_COUNTRY,
        WEATHER_CONDITION_AT_INCIDENT,
        HASHDIFF_CLAIM_TRAVEL_DETAIL as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt_aug__clm_clmd__sat_aug_claim_travel_detail') }}
    where CLAIM_HKEY is not null
