{{ config(materialized='view') }}

-- FEED for SAT_LNK_POLICY_PARTY_ROLE (target track): unions 5 feeder(s).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 3 payload column(s), 2 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_LNK_POLICY_PARTY_ROLE to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        POLICY_PARTY_HKEY__INSURED_MEMBER as POLICY_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        ATTRIBUTION_PERCENTAGE as ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE::timestamp_ntz as ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE::timestamp_ntz as ROLE_END_DATE,
        HASHDIFF_LNK_POLICY_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_ins_mbr') }}
    where POLICY_PARTY_HKEY__INSURED_MEMBER is not null
union all
    select
        POLICY_PARTY_HKEY__INSURED_MEMBER as POLICY_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        ATTRIBUTION_PERCENTAGE as ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE::timestamp_ntz as ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE::timestamp_ntz as ROLE_END_DATE,
        HASHDIFF_LNK_POLICY_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_ins_mbr_party_relation') }}
    where POLICY_PARTY_HKEY__INSURED_MEMBER is not null
union all
    select
        POLICY_PARTY_HKEY as POLICY_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        ATTRIBUTION_PERCENTAGE as ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE::timestamp_ntz as ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE::timestamp_ntz as ROLE_END_DATE,
        HASHDIFF_LNK_POLICY_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_policy_relation') }}
    where POLICY_PARTY_HKEY is not null
union all
    select
        POLICY_PARTY_HKEY__PROPOSER as POLICY_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        ATTRIBUTION_PERCENTAGE as ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE::timestamp_ntz as ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE::timestamp_ntz as ROLE_END_DATE,
        HASHDIFF_LNK_POLICY_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_prp') }}
    where POLICY_PARTY_HKEY__PROPOSER is not null
union all
    select
        POLICY_PARTY_HKEY__PROPOSER as POLICY_PARTY_HKEY,
        PARTY_ROLE_TYPE as PARTY_ROLE_TYPE,
        ROLE_SEQUENCE as ROLE_SEQUENCE,
        ATTRIBUTION_PERCENTAGE as ATTRIBUTION_PERCENTAGE,
        ROLE_EFFECTIVE_DATE::timestamp_ntz as ROLE_EFFECTIVE_DATE,
        ROLE_END_DATE::timestamp_ntz as ROLE_END_DATE,
        HASHDIFF_LNK_POLICY_PARTY_ROLE as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_prp_party_relation') }}
    where POLICY_PARTY_HKEY__PROPOSER is not null
