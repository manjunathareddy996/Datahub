{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_QUOTE_HEADER, QUOTE grain, one row per QUOTE_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per QUOTE_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_quote_header_opus_trv
--       MAXIMUS = sat_quote_header_maxi_trv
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
    'LEAD_REFERENCE',
    'PROSPECT_REFERENCE',
    'QUOTE_DATE',
    'QUOTE_REMARKS',
    'QUOTE_SOURCE',
    'QUOTE_STATUS',
    'REQUESTED_COVER_START_DATE',
    'REQUESTED_POLICY_TERM',
    'REQUESTED_SUM_INSURED'
] -%}
{%- set sources = [
    {'model': 'sat_quote_header_opus_trv', 'system': 'OPUS', 'columns': ['QUOTE_DATE']},
    {'model': 'sat_quote_header_maxi_trv', 'system': 'MAXIMUS', 'columns': ['LEAD_REFERENCE', 'PROSPECT_REFERENCE', 'QUOTE_REMARKS', 'QUOTE_SOURCE', 'QUOTE_STATUS', 'REQUESTED_COVER_START_DATE', 'REQUESTED_POLICY_TERM', 'REQUESTED_SUM_INSURED']}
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
    qualify row_number() over (partition by QUOTE_HKEY order by LOAD_DATETIME desc) = 1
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
