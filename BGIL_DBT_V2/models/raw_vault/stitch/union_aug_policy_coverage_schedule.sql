{{ config(materialized='view') }}
-- FEED for the merged SAT_AUG_POLICY_COVERAGE_SCHEDULE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK). Replaces the old satfeeds / per-source unions of the four LOBs.
--       MAXIMUS = stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_cov, stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_cov_covp_sp_pv, stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_rskp_sp_pv
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     POLICY_HKEY is carried as a plain column for joins to the parent.
--   * Rows with the same key, system and multi-active key are MERGED into one row, not picked: one cover is split
--     at source over COVER_DETAILS (cover code, event code) and COVER_PROPERTY (deductible, max period, FAC RI %...),
--     and both rows land on the same key because COVERAGE_SEQUENCE_CK (POL_RISK_ID) is null at source. Picking one
--     row kept the null-padded COVER_DETAILS row and lost the property values. Each payload column now takes the
--     first non-null value, latest LOAD_DATETIME first, then source priority (COVER_PROPERTY, COVER_DETAILS,
--     RISK_PROPERTY). HASHDIFF is recomputed on the merged row (same columns as the stg2s). Rows with a NULL key are dropped.
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
{%- set payload = [
    'ACE_VARIANT_DEDUCTIBLE_AMOUNT',
    'AMBULANCE_SUB_COVER_VALUE',
    'BENEFIT_UNIT_IN_HOURS',
    'BUSINESS_EVENT_CODE',
    'COMMON_CARRIER_TYPE',
    'COVERAGE_BASE_CURRENCY_CODE',
    'COVERAGE_LEVEL_EXCHANGE_RATE',
    'COVERAGE_MANUAL_DESCRIPTION',
    'COVERAGE_SUM_INSURED_CURRENCY_CODE',
    'COVERAGE_TERM',
    'COVERAGE_TRANSACTION_CURRENCY_CODE',
    'DEDUCTIBLE_AMOUNT_FOR_INDIA_LOSSES',
    'DEDUCTIBLE_AMOUNT_FOR_OVERSEAS_LOSSES',
    'DEDUCTIBLE_APPLICATION_BASIS',
    'DEDUCTIBLE_COMPUTATION_BASIS',
    'DEDUCTIBLE_DESCRIPTOR',
    'FACULTATIVE_REINSURANCE_INDICATOR',
    'FACULTATIVE_REINSURANCE_PERCENTAGE',
    'MAXIMUM_COVER_PERIOD_DAYS',
    'MAXIMUM_SUM_INSURED',
    'NUMBER_OF_DAYS_COVERED',
    'NUMBER_OF_WEEKS_COVERED',
    'PAYOUT_OPTION',
    'PREMIUM_FOR_COVERAGE_IN_BASE_CURRENCY',
    'SUB_LIMIT_DETAIL',
    'SUM_INSURED_IN_BASE_CURRENCY',
    'TRAVEL_INCONVENIENCE_SUB_COVER_VALUE',
    'TRIP_CANCELLATION_SUB_COVER_VALUE',
    'TRIP_DELAY_OPTION'
] -%}
{%- set sources = [
    'stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_cov_covp_sp_pv',
    'stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_cov',
    'stg2_mt__aug_policy_coverage_schedule__uwr_pol_ins_rskp_sp_pv'
] %}
with unioned as (
    {%- for m in sources %}
    select
        POLICY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        COVERAGE_REFERENCE_CK,
        COVERAGE_SEQUENCE_CK,
        {%- for c in payload %}
        {{ c }},
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(m) }}
    where POLICY_HKEY is not null
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
merged as (
    select
        POLICY_HKEY,
        SOURCE_SYSTEM,
        COVERAGE_REFERENCE_CK,
        COVERAGE_SEQUENCE_CK,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by POLICY_HKEY, SOURCE_SYSTEM, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK
            order by LOAD_DATETIME desc, SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (
            partition by POLICY_HKEY, SOURCE_SYSTEM, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK
        ) as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by POLICY_HKEY, SOURCE_SYSTEM, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK
        order by LOAD_DATETIME desc, SOURCE_RANK
    ) = 1
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    COVERAGE_REFERENCE_CK,
    COVERAGE_SEQUENCE_CK,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=['COVERAGE_REFERENCE_CK', 'COVERAGE_SEQUENCE_CK'] + payload, alias='HASHDIFF', is_hashdiff=true) }},
    max(SOURCE_LOAD_DATETIME) over (partition by POLICY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from merged
