{{ config(materialized='view') }}

-- FEED for SAT_COVERAGE_DEFINITION (target track): unions 5 feeder(s) (merged with the former aug feed).
--
-- Payload is the union over ALL feeders, null-padded to the SATELLITE -- not to any one
-- feeder group (BUILD_RULES 6). 5 payload column(s), 0 child-key column(s).
--
-- The hashdiff is renamed here from the wide stage's HASHDIFF_COVERAGE_DEFINITION to the bare HASHDIFF the sibling
-- writes on all 45 of its satellites. The wide stage cannot use the bare name because
-- 27 views feed more than one sibling-built satellite (BD7 / BUILD_RULES 12).

    select
        COVERAGE_HKEY as COVERAGE_HKEY,
        COVERAGE_DESCRIPTION as COVERAGE_DESCRIPTION,
        COVERAGE_NAME as COVERAGE_NAME,
        PERIL_COVERED as PERIL_COVERED,
        null as COVERAGE_PLAN_VARIANT,
        null as LEADING_COVER_INDICATOR,
        HASHDIFF_COVERAGE_DEFINITION as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_ins_cov') }}
    where COVERAGE_HKEY is not null
union all
    select
        COVERAGE_HKEY as COVERAGE_HKEY,
        COVERAGE_DESCRIPTION as COVERAGE_DESCRIPTION,
        COVERAGE_NAME as COVERAGE_NAME,
        PERIL_COVERED as PERIL_COVERED,
        COVERAGE_PLAN_VARIANT as COVERAGE_PLAN_VARIANT,
        LEADING_COVER_INDICATOR as LEADING_COVER_INDICATOR,
        HASHDIFF_COVERAGE_DEFINITION as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_ins_cov_covp_sp_pv') }}
    where COVERAGE_HKEY is not null
union all
    select
        COVERAGE_HKEY as COVERAGE_HKEY,
        COVERAGE_DESCRIPTION as COVERAGE_DESCRIPTION,
        COVERAGE_NAME as COVERAGE_NAME,
        PERIL_COVERED as PERIL_COVERED,
        COVERAGE_PLAN_VARIANT as COVERAGE_PLAN_VARIANT,
        LEADING_COVER_INDICATOR as LEADING_COVER_INDICATOR,
        HASHDIFF_COVERAGE_DEFINITION as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_pol_ins_rskp_sp_pv') }}
    where COVERAGE_HKEY is not null
union all
    select
        COVERAGE_HKEY as COVERAGE_HKEY,
        COVERAGE_DESCRIPTION as COVERAGE_DESCRIPTION,
        COVERAGE_NAME as COVERAGE_NAME,
        PERIL_COVERED as PERIL_COVERED,
        COVERAGE_PLAN_VARIANT as COVERAGE_PLAN_VARIANT,
        LEADING_COVER_INDICATOR as LEADING_COVER_INDICATOR,
        HASHDIFF_COVERAGE_DEFINITION as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv') }}
    where COVERAGE_HKEY is not null
union all
    select
        COVERAGE_HKEY as COVERAGE_HKEY,
        COVERAGE_DESCRIPTION as COVERAGE_DESCRIPTION,
        COVERAGE_NAME as COVERAGE_NAME,
        PERIL_COVERED as PERIL_COVERED,
        COVERAGE_PLAN_VARIANT as COVERAGE_PLAN_VARIANT,
        LEADING_COVER_INDICATOR as LEADING_COVER_INDICATOR,
        HASHDIFF_COVERAGE_DEFINITION as HASHDIFF,
        LOAD_DATETIME, RECORD_SOURCE
    from {{ ref('stg2_mt__uwr_qpd_rskl_rskp_rl_pv') }}
    where COVERAGE_HKEY is not null
