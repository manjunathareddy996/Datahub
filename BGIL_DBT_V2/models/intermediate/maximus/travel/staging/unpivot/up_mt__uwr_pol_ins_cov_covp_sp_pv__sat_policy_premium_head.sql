{{ config(materialized='view') }}

-- UNPIVOT for SAT_POLICY_PREMIUM_HEAD from
--   NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW
-- one row PER INSTANCE: 9 branch(es).
--
-- Each branch below is ONE instance of the satellite, carrying all of its own
-- attributes on a single row and discriminated by ADJUSTED_INDICATOR, COVERAGE_REFERENCE, PREMIUM_HEAD_CODE, SECTION.
-- The hash is taken once, downstream, by stg2_mt_up__uwr_pol_ins_cov_covp_sp_pv__sat_policy_premium_head.
--
-- Payload is null-padded to the SATELLITE's full payload (4 column(s)), not to this
-- feeder's columns, so every feeder of SAT_POLICY_PREMIUM_HEAD is union-compatible (BUILD_RULES 6).
--
-- Instances on this view:
--   accidental_premium_ace_cover_n           1 attribute(s)
--   cover_old_premium_cover_n                1 attribute(s)
--   cover_premium_cover_n                    1 attribute(s)
--   emergency_hospitalization_sickness_premi_f55d63 1 attribute(s)
--   loading_cover_n                          1 attribute(s)
--   net_premium_cover_n                      1 attribute(s)
--   net_premium_without_loading_discount_cover_n 1 attribute(s)
--   rateace_domestic_cover_n                 1 attribute(s)
--   updated_cover_premium_base_ccy_cover_n   1 attribute(s)

-- INCREMENTAL VIEW: returns only rows whose REC_REFRESH_AT is after the latest
-- LOAD_DATETIME this feeder already wrote to SAT_POLICY_PREMIUM_HEAD.
--   Incremental (default):  dbt run -s +sat_policy_premium_head
--   Full load:              dbt run -s +sat_policy_premium_head --vars '{full_load: true}'
--   (--full-refresh, or SAT_POLICY_PREMIUM_HEAD not existing yet, also gives full data)
--
-- Amount columns are guarded with try_to_number: a non-numeric source value (e.g. 'NO') becomes NULL and the
-- branch drops the row, so it cannot fail the NUMBER cast in union_policy_premium_head. The original text is kept
-- (not the converted number) so HASHDIFF stays the same for existing rows. PREMIUM_BASIS is free text, not guarded.


with src as (
    select *
    from {{ ref('resolved_mt__uwr_pol_ins_cov_covp_sp_pv') }}
)

    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '')), '#') as COVERAGE_REFERENCE,
        'ACCIDENTAL_PREMIUM_ACE' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        iff(try_to_number(accidental_premiumace, 38, 10) is not null, accidental_premiumace, null) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(accidental_premiumace, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        'RISK:' || nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(w2_cover_code), '') as COVERAGE_REFERENCE,
        'COVER_OLD_PREMIUM' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        iff(try_to_number(old_premium, 38, 10) is not null, old_premium, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(old_premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        'RISK:' || nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(w2_cover_code), '') as COVERAGE_REFERENCE,
        'COVER_PREMIUM' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        iff(try_to_number(premium, 38, 10) is not null, premium, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '')), '#') as COVERAGE_REFERENCE,
        'EMERGENCY_HOSPITALIZATION_SICKNESS_PREMIUM' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        iff(try_to_number(emergency_hospitalization_for_sickness_premium, 38, 10) is not null, emergency_hospitalization_for_sickness_premium, null) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(emergency_hospitalization_for_sickness_premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '')), '#') as COVERAGE_REFERENCE,
        'LOADING' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        iff(try_to_number(loading, 38, 10) is not null, loading, null) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(loading, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '')), '#') as COVERAGE_REFERENCE,
        'NET_PREMIUM' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        iff(try_to_number(net_premium, 38, 10) is not null, net_premium, null) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(net_premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || coalesce(nullif(trim(w2_cover_code), ''), '')), '#') as COVERAGE_REFERENCE,
        'NET_PREMIUM_WITHOUT_LOADING_DISCOUNT' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        iff(try_to_number(net_premium_without_loading_discount, 38, 10) is not null, net_premium_without_loading_discount, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(net_premium_without_loading_discount, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        'RISK:' || nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(w2_cover_code), '') as COVERAGE_REFERENCE,
        'RATEACE_DOMESTIC' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        rate_basisace_domestic as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where rate_basisace_domestic is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        'RISK:' || nullif(trim(w1_pol_risk_id), '') || '#' || nullif(trim(w2_cover_code), '') as COVERAGE_REFERENCE,
        'UPDATED_COVER_PREMIUM_BASE_CCY' as PREMIUM_HEAD_CODE,
        'COVER' as SECTION,
        iff(try_to_number(cover_premium_in_base_currency, 38, 10) is not null, cover_premium_in_base_currency, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where cover_premium_in_base_currency is not null
