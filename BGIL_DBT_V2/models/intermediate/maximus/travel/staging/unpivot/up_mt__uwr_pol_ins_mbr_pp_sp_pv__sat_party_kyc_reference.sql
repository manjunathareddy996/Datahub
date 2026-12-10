{{ config(materialized='view') }}
-- Copied from maximus_travel_dv_dbt. The old custom watermark (adapter.get_relation on the sat +
-- rec_refresh_at filter) is REMOVED: this view always reads the full source.

-- UNPIVOT for SAT_PARTY_KYC_REFERENCE from
--   NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW
-- one row PER INSTANCE: 2 branch(es).
--
-- Each branch below is ONE instance of the satellite, carrying all of its own
-- attributes on a single row and discriminated by KYC_REFERENCE_TYPE.
-- The hash is taken once, downstream, by stg2_mt_up__uwr_pol_ins_mbr_pp_sp_pv__sat_party_kyc_reference.
--
-- Payload is null-padded to the SATELLITE's full payload (1 column(s)), not to this
-- feeder's columns, so every feeder of SAT_PARTY_KYC_REFERENCE is union-compatible (BUILD_RULES 6).
--
-- Instances on this view:
--   proof_of_address                         1 attribute(s)
--   proof_of_identity                        1 attribute(s)


with src as (
    select *
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
)

    select
        nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'') as PARTY_BK__INSURED_MEMBER,
        'PROOF_OF_ADDRESS' as KYC_REFERENCE_TYPE,
        poa_status as VERIFICATION_STATUS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where poa_status is not null
union all
    select
        nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'') as PARTY_BK__INSURED_MEMBER,
        'PROOF_OF_IDENTITY' as KYC_REFERENCE_TYPE,
        poi_status as VERIFICATION_STATUS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where poi_status is not null
