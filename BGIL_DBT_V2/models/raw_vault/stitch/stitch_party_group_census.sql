{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_PARTY_GROUP_CENSUS, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_party_group_census_opus_prtnr
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. PARTY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
--   * HISTORY MODE (dbt run --full-refresh, or --vars '{load_history: true}'): every LOB-sat row is read, and
--     one row per DISTINCT LOB-sat row is produced (rows that share the same LOAD_DATETIME are all kept). For each
--     timeline row, the source that owns it gives that exact row; every other source gives its latest row with
--     LOAD_DATETIME <= that row's (ASOF JOIN). Then the same coalesce applies.
{%- set load_history = flags.FULL_REFRESH or var('load_history', false) -%}
{%- set grain = 'PARTY_HKEY, SOURCE_SYSTEM, TL_OWNER, TL_ROW_ID' if load_history else 'PARTY_HKEY, SOURCE_SYSTEM' -%}
{%- set payload = [
    'ACTIVE_INDICATOR',
    'DESIGNATION_BAND',
    'EMPLOYEE_ID',
    'LOCATION_REFERENCE',
    'MEMBER_REFERENCE'
] -%}
{%- set sources = [
    {'model': 'sat_party_group_census_opus_prtnr', 'system': 'OPUS', 'columns': ['ACTIVE_INDICATOR', 'DESIGNATION_BAND', 'EMPLOYEE_ID', 'LOCATION_REFERENCE', 'MEMBER_REFERENCE']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        PARTY_HKEY,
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
    {%- if not load_history %}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
    {%- endif %}
),
{%- endfor %}
{%- if load_history %}
{%- for s in sources %}
hist_{{ loop.index }} as (
    select distinct
        PARTY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        {{ c }},
        {%- endfor %}
        LOAD_DATETIME,
        SOURCE_RANK,
        hash(PARTY_HKEY, SOURCE_SYSTEM{% for c in payload %}, {{ c }}{% endfor %}, LOAD_DATETIME) as ROW_ID
    from src_{{ loop.index }}
    where LOAD_DATETIME is not null
),
{%- endfor %}
timeline as (
    {%- for s in sources %}
    select PARTY_HKEY, SOURCE_SYSTEM, LOAD_DATETIME as POINT, {{ loop.index }} as TL_OWNER, ROW_ID as TL_ROW_ID
    from hist_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
{%- for s in sources %}
asof_{{ loop.index }} as (
    -- timeline rows owned by this source: that exact LOB-sat row
    select
        tl.PARTY_HKEY,
        tl.SOURCE_SYSTEM,
        {%- for c in payload %}
        s.{{ c }},
        {%- endfor %}
        tl.POINT as LOAD_DATETIME,
        s.SOURCE_RANK,
        tl.TL_OWNER,
        tl.TL_ROW_ID
    from timeline tl
    join hist_{{ loop.index }} s on s.ROW_ID = tl.TL_ROW_ID
    where tl.TL_OWNER = {{ loop.index }}
    union all
    -- all other timeline rows: this source's latest row at or before that row's LOAD_DATETIME
    select
        tl.PARTY_HKEY,
        tl.SOURCE_SYSTEM,
        {%- for c in payload %}
        s.{{ c }},
        {%- endfor %}
        tl.POINT as LOAD_DATETIME,
        s.SOURCE_RANK,
        tl.TL_OWNER,
        tl.TL_ROW_ID
    from (select * from timeline where TL_OWNER <> {{ loop.index }}) tl
    asof join hist_{{ loop.index }} s
        match_condition (tl.POINT >= s.LOAD_DATETIME)
        on tl.PARTY_HKEY = s.PARTY_HKEY and tl.SOURCE_SYSTEM = s.SOURCE_SYSTEM
),
{%- endfor %}
{%- endif %}
unioned as (
    {%- for s in sources %}
    {%- if load_history %}
    select * from asof_{{ loop.index }} where SOURCE_RANK is not null
    {%- else %}
    select * from src_{{ loop.index }}
    {%- endif %}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        PARTY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by {{ grain }} order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by {{ grain }}) as LOAD_DATETIME,
        {%- if load_history %}
        TL_OWNER,
        TL_ROW_ID,
        {%- endif %}
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by {{ grain }} order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
