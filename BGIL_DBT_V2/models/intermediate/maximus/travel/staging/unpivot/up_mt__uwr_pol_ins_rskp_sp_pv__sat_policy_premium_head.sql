{{ config(materialized='view') }}

-- UNPIVOT for SAT_POLICY_PREMIUM_HEAD from
--   NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW
-- one row PER INSTANCE: 7 branch(es).
--
-- Each branch below is ONE instance of the satellite, carrying all of its own
-- attributes on a single row and discriminated by ADJUSTED_INDICATOR, COVERAGE_REFERENCE, PREMIUM_HEAD_CODE, SECTION.
-- The hash is taken once, downstream, by stg2_mt_up__uwr_pol_ins_rskp_sp_pv__sat_policy_premium_head.
--
-- Payload is null-padded to the SATELLITE's full payload (4 column(s)), not to this
-- feeder's columns, so every feeder of SAT_POLICY_PREMIUM_HEAD is union-compatible (BUILD_RULES 6).
--
-- Instances on this view:
--   endorsement_premium_risk_n               1 attribute(s)
--   net_premium_premium_ccy_risk_n           1 attribute(s)
--   premium_risk_n                           1 attribute(s)
--   premium_bhd_risk_n                       1 attribute(s)
--   risk_premium_base_ccy_risk_n             1 attribute(s)
--   risk_premium_txn_ccy_risk_n              1 attribute(s)
--   total_fees_risk_n                        1 attribute(s)

-- INCREMENTAL VIEW: returns only rows whose REC_REFRESH_AT is after the latest
-- LOAD_DATETIME this feeder already wrote to SAT_POLICY_PREMIUM_HEAD.
--   Incremental (default):  dbt run -s +sat_policy_premium_head
--   Full load:              dbt run -s +sat_policy_premium_head --vars '{full_load: true}'
--   (--full-refresh, or SAT_POLICY_PREMIUM_HEAD not existing yet, also gives full data)
--
-- Amount columns are guarded with try_to_number: a non-numeric source value (e.g. 'NO') becomes NULL and the
-- branch drops the row, so it cannot fail the NUMBER cast in union_policy_premium_head. The original text is kept
-- (not the converted number) so HASHDIFF stays the same for existing rows.


with src as (
    select *
    from {{ ref('resolved_mt__uwr_pol_ins_rskp_sp_pv') }}
)

    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'ENDORSEMENT_PREMIUM' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(endorsement_premium, 38, 10) is not null, endorsement_premium, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(endorsement_premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'NET_PREMIUM_PREMIUM_CCY' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        cast(null as varchar) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        iff(try_to_number(net_premium_in_premium_currency, 38, 10) is not null, net_premium_in_premium_currency, null) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(net_premium_in_premium_currency, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'PREMIUM' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(premium, 38, 10) is not null, premium, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(premium, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'PREMIUM_BHD' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(premium_in_bhd, 38, 10) is not null, premium_in_bhd, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(premium_in_bhd, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'RISK_PREMIUM_BASE_CCY' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(risk_premium_in_base_currency, 38, 10) is not null, risk_premium_in_base_currency, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(risk_premium_in_base_currency, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'RISK_PREMIUM_TXN_CCY' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(risk_premium_in_transaction_currency, 38, 10) is not null, risk_premium_in_transaction_currency, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(risk_premium_in_transaction_currency, 38, 10) is not null
union all
    select
        nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'') as POLICY_BK,
        'N' as ADJUSTED_INDICATOR,
        coalesce(nullif(trim(coalesce(nullif(trim(w1_pol_risk_id), ''), '') || '#' || 'ALL'), '#ALL'),'') as COVERAGE_REFERENCE,
        'TOTAL_FEES' as PREMIUM_HEAD_CODE,
        'RISK' as SECTION,
        iff(try_to_number(total_fees, 38, 10) is not null, total_fees, null) as BASE_AMOUNT,
        cast(null as varchar) as LOADING_AMOUNT,
        cast(null as varchar) as NET_HEAD_PREMIUM,
        cast(null as varchar) as PREMIUM_BASIS,
        rec_refresh_at,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as record_source
    from src
    where try_to_number(total_fees, 38, 10) is not null
