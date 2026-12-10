{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_POLICY_HEADER, POLICY grain, one row per POLICY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per POLICY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_policy_header_opus_prtnr, sat_policy_header_opus_trv
--       MAXIMUS = sat_policy_header_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * POLICY_SYSTEM_HKEY = hash(POLICY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. POLICY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'COVER_NOTE_DATE',
    'COVER_NOTE_REFERENCE',
    'CO_INSURANCE_INDICATOR',
    'CURRENCY_CODE',
    'FIRST_YEAR_INDICATOR',
    'ISSUE_DATE',
    'MASTER_POLICY_REFERENCE',
    'NUMBER_OF_LIVES_COVERED',
    'POLICYHOLDER_REFERENCE',
    'POLICY_CHANNEL_TYPE',
    'POLICY_NUMBER',
    'POLICY_REFERENCE_NUMBER',
    'POLICY_REMARKS',
    'POLICY_STATUS',
    'POLICY_SUB_STATUS',
    'POLICY_TERM',
    'POLICY_TYPE',
    'PREMIUM_FREQUENCY',
    'PREMIUM_PAYER_REFERENCE',
    'PRODUCT_REFERENCE',
    'RISK_END_TIME',
    'RISK_EXPIRY_DATE',
    'RISK_INCEPTION_DATE',
    'RISK_START_TIME',
    'RURAL_SECTOR_POLICY_INDICATOR',
    'SUM_INSURED_TOTAL'
] -%}
{%- set sources = [
    {'model': 'sat_policy_header_opus_prtnr', 'system': 'OPUS', 'columns': ['MASTER_POLICY_REFERENCE', 'POLICY_REFERENCE_NUMBER', 'POLICY_TERM', 'RISK_EXPIRY_DATE', 'RISK_INCEPTION_DATE']},
    {'model': 'sat_policy_header_opus_trv', 'system': 'OPUS', 'columns': ['COVER_NOTE_DATE', 'COVER_NOTE_REFERENCE', 'ISSUE_DATE', 'MASTER_POLICY_REFERENCE', 'NUMBER_OF_LIVES_COVERED', 'POLICY_NUMBER', 'POLICY_TYPE', 'RISK_EXPIRY_DATE', 'RISK_INCEPTION_DATE', 'RURAL_SECTOR_POLICY_INDICATOR', 'SUM_INSURED_TOTAL']},
    {'model': 'sat_policy_header_maxi_trv', 'system': 'MAXIMUS', 'columns': ['CO_INSURANCE_INDICATOR', 'CURRENCY_CODE', 'FIRST_YEAR_INDICATOR', 'POLICYHOLDER_REFERENCE', 'POLICY_CHANNEL_TYPE', 'POLICY_REFERENCE_NUMBER', 'POLICY_REMARKS', 'POLICY_STATUS', 'POLICY_SUB_STATUS', 'POLICY_TERM', 'POLICY_TYPE', 'PREMIUM_FREQUENCY', 'PREMIUM_PAYER_REFERENCE', 'PRODUCT_REFERENCE', 'RISK_END_TIME', 'RISK_EXPIRY_DATE', 'RISK_INCEPTION_DATE', 'RISK_START_TIME', 'SUM_INSURED_TOTAL']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        POLICY_HKEY,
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
    qualify row_number() over (partition by POLICY_HKEY order by LOAD_DATETIME desc) = 1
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
        POLICY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by POLICY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by POLICY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by POLICY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['POLICY_HKEY', 'SOURCE_SYSTEM'], alias='POLICY_SYSTEM_HKEY') }},
    POLICY_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
