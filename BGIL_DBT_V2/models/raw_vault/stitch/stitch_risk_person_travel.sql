{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_RISK_PERSON_TRAVEL, RISK_OBJECT grain, one row per RISK_OBJECT_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per RISK_OBJECT_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_risk_person_travel_opus_trv
--       MAXIMUS = sat_risk_person_travel_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * RISK_OBJECT_SYSTEM_HKEY = hash(RISK_OBJECT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. RISK_OBJECT_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'ALTITUDE_LIMIT',
    'ARRIVAL_COUNTRY',
    'ARRIVAL_DATE',
    'ARRIVAL_TIME',
    'COVER_TRIP_TYPE',
    'DEPARTURE_AIRPORT_CODE',
    'DEPARTURE_COUNTRY',
    'DEPARTURE_TIME',
    'DESTINATION_CONTINENT',
    'DESTINATION_COUNTRY',
    'FLIGHT_ITINERARY_DETAIL',
    'FLIGHT_NUMBER',
    'GEOGRAPHICAL_ZONE',
    'GUIDED_TOUR_INDICATOR',
    'MODE_OF_TRANSPORT',
    'OVERSEAS_STAY_DAYS',
    'PASSPORT_NUMBER',
    'PLAN_NAME',
    'PRIORITY_MEMBER_INDICATOR',
    'RISK_COVER_EXPIRY_DATE',
    'RISK_COVER_INCEPTION_DATE',
    'RISK_PLAN_CODE',
    'STANDARD_RISK_INDICATOR',
    'TRIP_COVERAGE_BASIS',
    'TRIP_DESCRIPTION',
    'TRIP_DURATION',
    'TRIP_DURATION_TYPE',
    'TRIP_END_DATE',
    'TRIP_ORIGIN_PLACE',
    'TRIP_START_DATE',
    'TRIP_TYPE',
    'UHC_CODE',
    'VISA_APPLICATION_NUMBER',
    'VISA_TYPE'
] -%}
{%- set sources = [
    {'model': 'sat_risk_person_travel_opus_trv', 'system': 'OPUS', 'columns': ['DESTINATION_COUNTRY', 'GEOGRAPHICAL_ZONE', 'PASSPORT_NUMBER', 'TRIP_DURATION', 'TRIP_END_DATE', 'TRIP_START_DATE', 'TRIP_TYPE', 'VISA_TYPE', 'ALTITUDE_LIMIT', 'MODE_OF_TRANSPORT']},
    {'model': 'sat_risk_person_travel_maxi_trv', 'system': 'MAXIMUS', 'columns': ['DESTINATION_COUNTRY', 'GEOGRAPHICAL_ZONE', 'TRIP_DURATION', 'TRIP_END_DATE', 'TRIP_START_DATE', 'TRIP_TYPE', 'ARRIVAL_COUNTRY', 'ARRIVAL_DATE', 'ARRIVAL_TIME', 'COVER_TRIP_TYPE', 'DEPARTURE_AIRPORT_CODE', 'DEPARTURE_COUNTRY', 'DEPARTURE_TIME', 'DESTINATION_CONTINENT', 'FLIGHT_ITINERARY_DETAIL', 'FLIGHT_NUMBER', 'GUIDED_TOUR_INDICATOR', 'OVERSEAS_STAY_DAYS', 'PLAN_NAME', 'PRIORITY_MEMBER_INDICATOR', 'RISK_COVER_EXPIRY_DATE', 'RISK_COVER_INCEPTION_DATE', 'RISK_PLAN_CODE', 'STANDARD_RISK_INDICATOR', 'TRIP_COVERAGE_BASIS', 'TRIP_DESCRIPTION', 'TRIP_DURATION_TYPE', 'TRIP_ORIGIN_PLACE', 'UHC_CODE', 'VISA_APPLICATION_NUMBER']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        RISK_OBJECT_HKEY,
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
    qualify row_number() over (partition by RISK_OBJECT_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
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
        RISK_OBJECT_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['RISK_OBJECT_HKEY', 'SOURCE_SYSTEM'], alias='RISK_OBJECT_SYSTEM_HKEY') }},
    RISK_OBJECT_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
