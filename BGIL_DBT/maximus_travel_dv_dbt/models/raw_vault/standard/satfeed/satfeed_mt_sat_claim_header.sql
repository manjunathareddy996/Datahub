{{ config(materialized='view') }}

-- FEED for SAT_CLAIM_HEADER (target track): unions 5 feeder(s).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 14 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_CLAIM_HEADER to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        CLAIM_HKEY as CLAIM_HKEY,
        CATASTROPHE_CODE as CATASTROPHE_CODE,
        CLAIM_CATEGORY as CLAIM_CATEGORY,
        CLAIM_HANDLER_REFERENCE as CLAIM_HANDLER_REFERENCE,
        CLAIM_REFERENCE_NUMBER as CLAIM_REFERENCE_NUMBER,
        CLAIM_STATUS as CLAIM_STATUS,
        CLAIM_SUB_STATUS as CLAIM_SUB_STATUS,
        CLAIM_TYPE as CLAIM_TYPE,
        HANDLING_ORG_UNIT_CODE as HANDLING_ORG_UNIT_CODE,
        INTIMATED_BY_ROLE as INTIMATED_BY_ROLE,
        INTIMATION_CHANNEL as INTIMATION_CHANNEL,
        LOSS_DATE::timestamp_ntz as LOSS_DATE,
        NOTIFICATION_DATE::timestamp_ntz as NOTIFICATION_DATE,
        PRIORITY_CODE as PRIORITY_CODE,
        REGISTRATION_DATE::timestamp_ntz as REGISTRATION_DATE,
        HASHDIFF_CLAIM_HEADER as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CATASTROPHE_CODE as CATASTROPHE_CODE,
        CLAIM_CATEGORY as CLAIM_CATEGORY,
        CLAIM_HANDLER_REFERENCE as CLAIM_HANDLER_REFERENCE,
        CLAIM_REFERENCE_NUMBER as CLAIM_REFERENCE_NUMBER,
        CLAIM_STATUS as CLAIM_STATUS,
        CLAIM_SUB_STATUS as CLAIM_SUB_STATUS,
        CLAIM_TYPE as CLAIM_TYPE,
        HANDLING_ORG_UNIT_CODE as HANDLING_ORG_UNIT_CODE,
        INTIMATED_BY_ROLE as INTIMATED_BY_ROLE,
        INTIMATION_CHANNEL as INTIMATION_CHANNEL,
        LOSS_DATE::timestamp_ntz as LOSS_DATE,
        NOTIFICATION_DATE::timestamp_ntz as NOTIFICATION_DATE,
        PRIORITY_CODE as PRIORITY_CODE,
        REGISTRATION_DATE::timestamp_ntz as REGISTRATION_DATE,
        HASHDIFF_CLAIM_HEADER as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clma_msp_msd_prop_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CATASTROPHE_CODE as CATASTROPHE_CODE,
        CLAIM_CATEGORY as CLAIM_CATEGORY,
        CLAIM_HANDLER_REFERENCE as CLAIM_HANDLER_REFERENCE,
        CLAIM_REFERENCE_NUMBER as CLAIM_REFERENCE_NUMBER,
        CLAIM_STATUS as CLAIM_STATUS,
        CLAIM_SUB_STATUS as CLAIM_SUB_STATUS,
        CLAIM_TYPE as CLAIM_TYPE,
        HANDLING_ORG_UNIT_CODE as HANDLING_ORG_UNIT_CODE,
        INTIMATED_BY_ROLE as INTIMATED_BY_ROLE,
        INTIMATION_CHANNEL as INTIMATION_CHANNEL,
        LOSS_DATE::timestamp_ntz as LOSS_DATE,
        NOTIFICATION_DATE::timestamp_ntz as NOTIFICATION_DATE,
        PRIORITY_CODE as PRIORITY_CODE,
        REGISTRATION_DATE::timestamp_ntz as REGISTRATION_DATE,
        HASHDIFF_CLAIM_HEADER as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmap_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CATASTROPHE_CODE as CATASTROPHE_CODE,
        CLAIM_CATEGORY as CLAIM_CATEGORY,
        CLAIM_HANDLER_REFERENCE as CLAIM_HANDLER_REFERENCE,
        CLAIM_REFERENCE_NUMBER as CLAIM_REFERENCE_NUMBER,
        CLAIM_STATUS as CLAIM_STATUS,
        CLAIM_SUB_STATUS as CLAIM_SUB_STATUS,
        CLAIM_TYPE as CLAIM_TYPE,
        HANDLING_ORG_UNIT_CODE as HANDLING_ORG_UNIT_CODE,
        INTIMATED_BY_ROLE as INTIMATED_BY_ROLE,
        INTIMATION_CHANNEL as INTIMATION_CHANNEL,
        LOSS_DATE::timestamp_ntz as LOSS_DATE,
        NOTIFICATION_DATE::timestamp_ntz as NOTIFICATION_DATE,
        PRIORITY_CODE as PRIORITY_CODE,
        REGISTRATION_DATE::timestamp_ntz as REGISTRATION_DATE,
        HASHDIFF_CLAIM_HEADER as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmcov_msd_prop_pv') }}
    where CLAIM_HKEY is not null
union all
    select
        CLAIM_HKEY as CLAIM_HKEY,
        CATASTROPHE_CODE as CATASTROPHE_CODE,
        CLAIM_CATEGORY as CLAIM_CATEGORY,
        CLAIM_HANDLER_REFERENCE as CLAIM_HANDLER_REFERENCE,
        CLAIM_REFERENCE_NUMBER as CLAIM_REFERENCE_NUMBER,
        CLAIM_STATUS as CLAIM_STATUS,
        CLAIM_SUB_STATUS as CLAIM_SUB_STATUS,
        CLAIM_TYPE as CLAIM_TYPE,
        HANDLING_ORG_UNIT_CODE as HANDLING_ORG_UNIT_CODE,
        INTIMATED_BY_ROLE as INTIMATED_BY_ROLE,
        INTIMATION_CHANNEL as INTIMATION_CHANNEL,
        LOSS_DATE::timestamp_ntz as LOSS_DATE,
        NOTIFICATION_DATE::timestamp_ntz as NOTIFICATION_DATE,
        PRIORITY_CODE as PRIORITY_CODE,
        REGISTRATION_DATE::timestamp_ntz as REGISTRATION_DATE,
        HASHDIFF_CLAIM_HEADER as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_rska_properties_pv') }}
    where CLAIM_HKEY is not null
