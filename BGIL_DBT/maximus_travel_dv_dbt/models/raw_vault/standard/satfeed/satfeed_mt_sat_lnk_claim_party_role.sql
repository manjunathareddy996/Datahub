{{ config(materialized='view') }}
-- FEED for SAT_LNK_CLAIM_PARTY_ROLE (target track): unions 3 feeder(s).
--
-- Feeders: CLAIM_RESERVE (RESERVESTAKE), CLMPTY (STAKECODE), CLMRSK_PARTY (STAKECODE).
-- Not included: clmrsk_rska_msp_msd_prop_pv. It has 5 claim-party keys but a single
-- CLAIMANT_STAKE_CODE, so which key the stake belongs to is not defined in the map.
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_LNK_CLAIM_PARTY_ROLE to the
-- bare HASHDIFF the sibling writes on its satellites.
    select
        CLAIM_PARTY_HKEY as CLAIM_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        HASHDIFF_LNK_CLAIM_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_claim_reserve') }}
    where CLAIM_PARTY_HKEY is not null
union all
    select
        CLAIM_PARTY_HKEY as CLAIM_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        HASHDIFF_LNK_CLAIM_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmpty') }}
    where CLAIM_PARTY_HKEY is not null
union all
    select
        CLAIM_PARTY_HKEY as CLAIM_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        HASHDIFF_LNK_CLAIM_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__clm_clmd_clmrsk_party') }}
    where CLAIM_PARTY_HKEY is not null
