{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_COMMON_ADDRESS, LOCATION grain, one row per LOCATION_HKEY PER SYSTEM, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per LOCATION_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_common_address_opus_prtnr, sat_common_address_opus_trv
--       MAXIMUS = sat_common_address_maxi_prtnr, sat_common_address_maxi_trv
--     plain columns: first non-null in src_n order (= old union order); Opus and Maximus values are NEVER mixed.
--     variant columns (ADDRESS): the per-source objects of the LOB sats of the same system are MERGED
--     (flatten + object_agg); a source with no values is left out.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--   * LOCATION_SYSTEM_HKEY = hash(LOCATION_HKEY, SOURCE_SYSTEM) is the merged sat's key; LOCATION_HKEY is kept for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of that system, never current_timestamp.
--   * The variant columns are part of the HASHDIFF.
{%- set payload = ['ADDRESS', 'ADDRESS_TYPE_CODE', 'BUILDING_NAME', 'CARE_OF_NAME', 'CITY', 'COUNTRY_CODE', 'COUNTRY_NAME', 'DISTRICT', 'DOOR_NUMBER', 'FULL_ADDRESS_TEXT', 'LANDMARK', 'LOCALITY', 'POSTAL_CODE', 'POST_OFFICE_NAME', 'STATE_CODE', 'STATE_NAME', 'STREET_NAME'] %}
with
src_1 as (
    select
        LOCATION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ADDRESS,
        cast(null as varchar) as ADDRESS_TYPE_CODE,
        BUILDING_NAME,
        cast(null as varchar) as CARE_OF_NAME,
        CITY,
        COUNTRY_CODE,
        COUNTRY_NAME,
        cast(null as varchar) as DISTRICT,
        DOOR_NUMBER,
        cast(null as varchar) as FULL_ADDRESS_TEXT,
        cast(null as varchar) as LANDMARK,
        cast(null as varchar) as LOCALITY,
        POSTAL_CODE,
        cast(null as varchar) as POST_OFFICE_NAME,
        cast(null as varchar) as STATE_CODE,
        STATE_NAME,
        STREET_NAME,
        LOAD_DATETIME,
        1 as SOURCE_RANK
    from {{ ref('sat_common_address_opus_prtnr') }}
    qualify row_number() over (partition by LOCATION_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_2 as (
    select
        LOCATION_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        cast(null as variant) as ADDRESS,
        cast(null as varchar) as ADDRESS_TYPE_CODE,
        BUILDING_NAME,
        cast(null as varchar) as CARE_OF_NAME,
        CITY,
        cast(null as varchar) as COUNTRY_CODE,
        COUNTRY_NAME,
        cast(null as varchar) as DISTRICT,
        cast(null as varchar) as DOOR_NUMBER,
        cast(null as varchar) as FULL_ADDRESS_TEXT,
        cast(null as varchar) as LANDMARK,
        cast(null as varchar) as LOCALITY,
        POSTAL_CODE,
        cast(null as varchar) as POST_OFFICE_NAME,
        cast(null as varchar) as STATE_CODE,
        STATE_NAME,
        STREET_NAME,
        LOAD_DATETIME,
        2 as SOURCE_RANK
    from {{ ref('sat_common_address_opus_trv') }}
    qualify row_number() over (partition by LOCATION_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_3 as (
    select
        LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS,
        cast(null as varchar) as ADDRESS_TYPE_CODE,
        cast(null as varchar) as BUILDING_NAME,
        CARE_OF_NAME,
        CITY,
        cast(null as varchar) as COUNTRY_CODE,
        COUNTRY_NAME,
        DISTRICT,
        cast(null as varchar) as DOOR_NUMBER,
        FULL_ADDRESS_TEXT,
        LANDMARK,
        LOCALITY,
        POSTAL_CODE,
        POST_OFFICE_NAME,
        cast(null as varchar) as STATE_CODE,
        STATE_NAME,
        cast(null as varchar) as STREET_NAME,
        LOAD_DATETIME,
        3 as SOURCE_RANK
    from {{ ref('sat_common_address_maxi_prtnr') }}
    qualify row_number() over (partition by LOCATION_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_4 as (
    select
        LOCATION_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ADDRESS,
        ADDRESS_TYPE_CODE,
        cast(null as varchar) as BUILDING_NAME,
        CARE_OF_NAME,
        CITY,
        COUNTRY_CODE,
        COUNTRY_NAME,
        DISTRICT,
        cast(null as varchar) as DOOR_NUMBER,
        FULL_ADDRESS_TEXT,
        LANDMARK,
        LOCALITY,
        POSTAL_CODE,
        POST_OFFICE_NAME,
        STATE_CODE,
        STATE_NAME,
        cast(null as varchar) as STREET_NAME,
        LOAD_DATETIME,
        4 as SOURCE_RANK
    from {{ ref('sat_common_address_maxi_trv') }}
    qualify row_number() over (partition by LOCATION_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
unioned as (
    select * from src_1
    union all
    select * from src_2
    union all
    select * from src_3
    union all
    select * from src_4
),
stitched as (
    select
        LOCATION_HKEY,
        SOURCE_SYSTEM,
        first_value(ADDRESS_TYPE_CODE) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as ADDRESS_TYPE_CODE,
        first_value(BUILDING_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as BUILDING_NAME,
        first_value(CARE_OF_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CARE_OF_NAME,
        first_value(CITY) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CITY,
        first_value(COUNTRY_CODE) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as COUNTRY_CODE,
        first_value(COUNTRY_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as COUNTRY_NAME,
        first_value(DISTRICT) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as DISTRICT,
        first_value(DOOR_NUMBER) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as DOOR_NUMBER,
        first_value(FULL_ADDRESS_TEXT) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as FULL_ADDRESS_TEXT,
        first_value(LANDMARK) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as LANDMARK,
        first_value(LOCALITY) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as LOCALITY,
        first_value(POSTAL_CODE) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as POSTAL_CODE,
        first_value(POST_OFFICE_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as POST_OFFICE_NAME,
        first_value(STATE_CODE) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as STATE_CODE,
        first_value(STATE_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as STATE_NAME,
        first_value(STREET_NAME) ignore nulls over (
            partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as STREET_NAME,
        max(LOAD_DATETIME) over (partition by LOCATION_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by LOCATION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
),
v_ADDRESS as (
    select LOCATION_HKEY, SOURCE_SYSTEM, object_agg(k, val) as ADDRESS
    from (
        select u.LOCATION_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.ADDRESS) f
        qualify row_number() over (partition by u.LOCATION_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by LOCATION_HKEY, SOURCE_SYSTEM
),
joined as (
    select
        o.LOCATION_HKEY,
        o.SOURCE_SYSTEM,
        o.ADDRESS_TYPE_CODE,
        o.BUILDING_NAME,
        o.CARE_OF_NAME,
        o.CITY,
        o.COUNTRY_CODE,
        o.COUNTRY_NAME,
        o.DISTRICT,
        o.DOOR_NUMBER,
        o.FULL_ADDRESS_TEXT,
        o.LANDMARK,
        o.LOCALITY,
        o.POSTAL_CODE,
        o.POST_OFFICE_NAME,
        o.STATE_CODE,
        o.STATE_NAME,
        o.STREET_NAME,
        v_ADDRESS.ADDRESS::variant as ADDRESS,
        o.LOAD_DATETIME
    from one_row_per_system o
    left join v_ADDRESS on v_ADDRESS.LOCATION_HKEY = o.LOCATION_HKEY and v_ADDRESS.SOURCE_SYSTEM = o.SOURCE_SYSTEM
)
select
    {{ automate_dv.hash(columns=['LOCATION_HKEY', 'SOURCE_SYSTEM'], alias='LOCATION_SYSTEM_HKEY') }},
    LOCATION_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from joined
