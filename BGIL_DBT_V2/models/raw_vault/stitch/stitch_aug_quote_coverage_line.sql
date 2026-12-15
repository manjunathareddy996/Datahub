{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_AUG_QUOTE_COVERAGE_LINE, QUOTE grain, one row per QUOTE_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per QUOTE_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       MAXIMUS = sat_aug_quote_coverage_line_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * QUOTE_SYSTEM_HKEY = hash(QUOTE_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. QUOTE_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'ACE_VARIANT_DEDUCTIBLE_AMOUNT',
    'AMBULANCE_SUB_COVER_VALUE',
    'COMMON_CARRIER_TYPE',
    'COVERAGE_BASE_CURRENCY_CODE',
    'COVERAGE_END_DATE',
    'COVERAGE_LEVEL_EXCHANGE_RATE',
    'COVERAGE_LIMIT_AMOUNT',
    'COVERAGE_MANUAL_DESCRIPTION',
    'COVERAGE_PREMIUM_IN_BASE_CURRENCY',
    'COVERAGE_PREMIUM_IN_TRANSACTION_CURRENCY',
    'COVERAGE_START_DATE',
    'COVERAGE_SUM_INSURED_CURRENCY_CODE',
    'COVERAGE_SUM_INSURED_IN_BASE_CURRENCY',
    'COVERAGE_SUM_INSURED_IN_TRANSACTION_CURRENCY',
    'COVERAGE_TRANSACTION_CURRENCY_CODE',
    'CO_PAYMENT_PERCENTAGE',
    'DEDUCTIBLE_AMOUNT',
    'DEDUCTIBLE_AMOUNT_FOR_INDIA_LOSSES',
    'DEDUCTIBLE_AMOUNT_FOR_OVERSEAS_LOSSES',
    'DEDUCTIBLE_APPLICATION_BASIS',
    'DEDUCTIBLE_COMPUTATION_BASIS',
    'DEDUCTIBLE_DESCRIPTOR',
    'ENDORSEMENT_PREMIUM',
    'FACULTATIVE_REINSURANCE_INDICATOR',
    'FACULTATIVE_REINSURANCE_PERCENTAGE',
    'GROSS_PREMIUM',
    'MAXIMUM_COVER_PERIOD_DAYS',
    'MAXIMUM_SUM_INSURED',
    'NET_PREMIUM_IN_PREMIUM_CURRENCY',
    'NUMBER_OF_DAYS_COVERED',
    'NUMBER_OF_WEEKS_COVERED',
    'TRAVEL_INCONVENIENCE_SUB_COVER_VALUE',
    'TRIP_CANCELLATION_SUB_COVER_VALUE'
] -%}
{%- set sources = [
    {'model': 'sat_aug_quote_coverage_line_maxi_trv', 'system': 'MAXIMUS', 'columns': ['ACE_VARIANT_DEDUCTIBLE_AMOUNT', 'AMBULANCE_SUB_COVER_VALUE', 'COMMON_CARRIER_TYPE', 'COVERAGE_BASE_CURRENCY_CODE', 'COVERAGE_END_DATE', 'COVERAGE_LEVEL_EXCHANGE_RATE', 'COVERAGE_LIMIT_AMOUNT', 'COVERAGE_MANUAL_DESCRIPTION', 'COVERAGE_PREMIUM_IN_BASE_CURRENCY', 'COVERAGE_PREMIUM_IN_TRANSACTION_CURRENCY', 'COVERAGE_START_DATE', 'COVERAGE_SUM_INSURED_CURRENCY_CODE', 'COVERAGE_SUM_INSURED_IN_BASE_CURRENCY', 'COVERAGE_SUM_INSURED_IN_TRANSACTION_CURRENCY', 'COVERAGE_TRANSACTION_CURRENCY_CODE', 'CO_PAYMENT_PERCENTAGE', 'DEDUCTIBLE_AMOUNT', 'DEDUCTIBLE_AMOUNT_FOR_INDIA_LOSSES', 'DEDUCTIBLE_AMOUNT_FOR_OVERSEAS_LOSSES', 'DEDUCTIBLE_APPLICATION_BASIS', 'DEDUCTIBLE_COMPUTATION_BASIS', 'DEDUCTIBLE_DESCRIPTOR', 'ENDORSEMENT_PREMIUM', 'FACULTATIVE_REINSURANCE_INDICATOR', 'FACULTATIVE_REINSURANCE_PERCENTAGE', 'GROSS_PREMIUM', 'MAXIMUM_COVER_PERIOD_DAYS', 'MAXIMUM_SUM_INSURED', 'NET_PREMIUM_IN_PREMIUM_CURRENCY', 'NUMBER_OF_DAYS_COVERED', 'NUMBER_OF_WEEKS_COVERED', 'TRAVEL_INCONVENIENCE_SUB_COVER_VALUE', 'TRIP_CANCELLATION_SUB_COVER_VALUE']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        QUOTE_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c in s.columns %}
        {{ c }},
        {%- else %}
        cast(null as varchar) as {{ c }},
        {%- endif %}
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(s.model) }}
    qualify row_number() over (partition by QUOTE_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
{%- endfor %}
unioned as (
    {%- for s in sources %}
    select * from src_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        QUOTE_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by QUOTE_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by QUOTE_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['QUOTE_HKEY', 'SOURCE_SYSTEM'], alias='QUOTE_SYSTEM_HKEY') }},
    QUOTE_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
