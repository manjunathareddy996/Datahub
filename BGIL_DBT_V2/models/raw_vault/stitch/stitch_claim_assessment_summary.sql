{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_CLAIM_ASSESSMENT_SUMMARY, CLAIM grain, one row per CLAIM_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per CLAIM_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       MAXIMUS = sat_claim_assessment_summary_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. CLAIM_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'ADVISORY_COMMITTEE_REFERRAL_INDICATOR',
    'AT_FAULT_PARTY_DESCRIPTION',
    'LIVE_VIDEO_SURVEY_INDICATOR',
    'NET_ASSESSED_AMOUNT',
    'NON_MEDICAL_ADMISSIBILITY_COMMENTS',
    'NON_MEDICAL_ADMISSIBILITY_INDICATOR',
    'SAVINGS_AMOUNT',
    'SCRUTINY_STATUS',
    'SECTION_64VB_PREMIUM_REALISATION_STATUS',
    'SPOT_SURVEY_INDICATOR',
    'SURVEY_REQUIRED_INDICATOR'
] -%}
{%- set sources = [
    {'model': 'sat_claim_assessment_summary_maxi_trv', 'system': 'MAXIMUS', 'columns': ['NET_ASSESSED_AMOUNT', 'ADVISORY_COMMITTEE_REFERRAL_INDICATOR', 'AT_FAULT_PARTY_DESCRIPTION', 'LIVE_VIDEO_SURVEY_INDICATOR', 'NON_MEDICAL_ADMISSIBILITY_COMMENTS', 'NON_MEDICAL_ADMISSIBILITY_INDICATOR', 'SAVINGS_AMOUNT', 'SCRUTINY_STATUS', 'SECTION_64VB_PREMIUM_REALISATION_STATUS', 'SPOT_SURVEY_INDICATOR', 'SURVEY_REQUIRED_INDICATOR']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        CLAIM_HKEY,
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
    qualify row_number() over (partition by CLAIM_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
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
        CLAIM_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by CLAIM_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by CLAIM_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by CLAIM_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
