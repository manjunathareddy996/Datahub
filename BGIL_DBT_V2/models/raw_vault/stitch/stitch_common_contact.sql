{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_COMMON_CONTACT, PARTY grain, one row per PARTY_HKEY PER SYSTEM, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_common_contact_opus_prtnr, sat_common_contact_opus_trv
--       MAXIMUS = sat_common_contact_maxi_prtnr, sat_common_contact_maxi_trv
--     plain columns: first non-null in src_n order (= old union order); Opus and Maximus values are NEVER mixed.
--     variant columns (ALTERNATE_EMAIL_ADDRESS, EMAIL_ADDRESS, LANDLINE_NUMBER, MOBILE_NUMBER): the per-source objects of the LOB sats of the same system are MERGED
--     (flatten + object_agg); a source with no values is left out.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key; PARTY_HKEY is kept for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of that system, never current_timestamp.
--   * The variant columns are part of the HASHDIFF.
{%- set payload = ['ALTERNATE_EMAIL_ADDRESS', 'ALTERNATE_MOBILE_NUMBER', 'CONTACTVERIFICATIONREQUIREDINDICATOR', 'CONTACT_PERSON_NAME', 'CONTACT_POINT_USAGE', 'EMAIL_ADDRESS', 'FAX_NUMBER', 'LANDLINE_NUMBER', 'MOBILE_NUMBER', 'PREFERRED_CONTACT_TIME', 'SOCIALMEDIAHANDLE', 'STD_CODE', 'WEBSITEURL'] %}
with
src_1 as (
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ALTERNATE_EMAIL_ADDRESS,
        ALTERNATE_MOBILE_NUMBER,
        cast(null as varchar) as CONTACTVERIFICATIONREQUIREDINDICATOR,
        cast(null as varchar) as CONTACT_PERSON_NAME,
        cast(null as varchar) as CONTACT_POINT_USAGE,
        EMAIL_ADDRESS,
        FAX_NUMBER,
        LANDLINE_NUMBER,
        MOBILE_NUMBER,
        PREFERRED_CONTACT_TIME,
        cast(null as varchar) as SOCIALMEDIAHANDLE,
        STD_CODE,
        cast(null as varchar) as WEBSITEURL,
        LOAD_DATETIME,
        1 as SOURCE_RANK
    from {{ ref('sat_common_contact_opus_prtnr') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_2 as (
    select
        PARTY_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        cast(null as variant) as ALTERNATE_EMAIL_ADDRESS,
        cast(null as varchar) as ALTERNATE_MOBILE_NUMBER,
        cast(null as varchar) as CONTACTVERIFICATIONREQUIREDINDICATOR,
        cast(null as varchar) as CONTACT_PERSON_NAME,
        cast(null as varchar) as CONTACT_POINT_USAGE,
        EMAIL_ADDRESS,
        FAX_NUMBER,
        LANDLINE_NUMBER,
        MOBILE_NUMBER,
        cast(null as varchar) as PREFERRED_CONTACT_TIME,
        cast(null as varchar) as SOCIALMEDIAHANDLE,
        cast(null as varchar) as STD_CODE,
        cast(null as varchar) as WEBSITEURL,
        LOAD_DATETIME,
        2 as SOURCE_RANK
    from {{ ref('sat_common_contact_opus_trv') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_3 as (
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ALTERNATE_EMAIL_ADDRESS,
        ALTERNATE_MOBILE_NUMBER,
        CONTACTVERIFICATIONREQUIREDINDICATOR,
        CONTACT_PERSON_NAME,
        cast(null as varchar) as CONTACT_POINT_USAGE,
        EMAIL_ADDRESS,
        FAX_NUMBER,
        LANDLINE_NUMBER,
        MOBILE_NUMBER,
        cast(null as varchar) as PREFERRED_CONTACT_TIME,
        SOCIALMEDIAHANDLE,
        STD_CODE,
        WEBSITEURL,
        LOAD_DATETIME,
        3 as SOURCE_RANK
    from {{ ref('sat_common_contact_maxi_prtnr') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
),
src_4 as (
    select
        PARTY_HKEY,
        'MAXIMUS' as SOURCE_SYSTEM,
        ALTERNATE_EMAIL_ADDRESS,
        ALTERNATE_MOBILE_NUMBER,
        cast(null as varchar) as CONTACTVERIFICATIONREQUIREDINDICATOR,
        cast(null as varchar) as CONTACT_PERSON_NAME,
        CONTACT_POINT_USAGE,
        EMAIL_ADDRESS,
        FAX_NUMBER,
        LANDLINE_NUMBER,
        MOBILE_NUMBER,
        cast(null as varchar) as PREFERRED_CONTACT_TIME,
        SOCIALMEDIAHANDLE,
        STD_CODE,
        cast(null as varchar) as WEBSITEURL,
        LOAD_DATETIME,
        4 as SOURCE_RANK
    from {{ ref('sat_common_contact_maxi_trv') }}
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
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
        PARTY_HKEY,
        SOURCE_SYSTEM,
        first_value(ALTERNATE_MOBILE_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as ALTERNATE_MOBILE_NUMBER,
        first_value(CONTACTVERIFICATIONREQUIREDINDICATOR) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CONTACTVERIFICATIONREQUIREDINDICATOR,
        first_value(CONTACT_PERSON_NAME) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CONTACT_PERSON_NAME,
        first_value(CONTACT_POINT_USAGE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as CONTACT_POINT_USAGE,
        first_value(FAX_NUMBER) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as FAX_NUMBER,
        first_value(PREFERRED_CONTACT_TIME) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as PREFERRED_CONTACT_TIME,
        first_value(SOCIALMEDIAHANDLE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as SOCIALMEDIAHANDLE,
        first_value(STD_CODE) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as STD_CODE,
        first_value(WEBSITEURL) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as WEBSITEURL,
        max(LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
),
v_ALTERNATE_EMAIL_ADDRESS as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as ALTERNATE_EMAIL_ADDRESS
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.ALTERNATE_EMAIL_ADDRESS) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_EMAIL_ADDRESS as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as EMAIL_ADDRESS
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.EMAIL_ADDRESS) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_LANDLINE_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as LANDLINE_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.LANDLINE_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
v_MOBILE_NUMBER as (
    select PARTY_HKEY, SOURCE_SYSTEM, object_agg(k, val) as MOBILE_NUMBER
    from (
        select u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val
        from unioned u, lateral flatten(input => u.MOBILE_NUMBER) f
        qualify row_number() over (partition by u.PARTY_HKEY, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1
    )
    group by PARTY_HKEY, SOURCE_SYSTEM
),
joined as (
    select
        o.PARTY_HKEY,
        o.SOURCE_SYSTEM,
        o.ALTERNATE_MOBILE_NUMBER,
        o.CONTACTVERIFICATIONREQUIREDINDICATOR,
        o.CONTACT_PERSON_NAME,
        o.CONTACT_POINT_USAGE,
        o.FAX_NUMBER,
        o.PREFERRED_CONTACT_TIME,
        o.SOCIALMEDIAHANDLE,
        o.STD_CODE,
        o.WEBSITEURL,
        v_ALTERNATE_EMAIL_ADDRESS.ALTERNATE_EMAIL_ADDRESS::variant as ALTERNATE_EMAIL_ADDRESS,
        v_EMAIL_ADDRESS.EMAIL_ADDRESS::variant as EMAIL_ADDRESS,
        v_LANDLINE_NUMBER.LANDLINE_NUMBER::variant as LANDLINE_NUMBER,
        v_MOBILE_NUMBER.MOBILE_NUMBER::variant as MOBILE_NUMBER,
        o.LOAD_DATETIME
    from one_row_per_system o
    left join v_ALTERNATE_EMAIL_ADDRESS on v_ALTERNATE_EMAIL_ADDRESS.PARTY_HKEY = o.PARTY_HKEY and v_ALTERNATE_EMAIL_ADDRESS.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_EMAIL_ADDRESS on v_EMAIL_ADDRESS.PARTY_HKEY = o.PARTY_HKEY and v_EMAIL_ADDRESS.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_LANDLINE_NUMBER on v_LANDLINE_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_LANDLINE_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
    left join v_MOBILE_NUMBER on v_MOBILE_NUMBER.PARTY_HKEY = o.PARTY_HKEY and v_MOBILE_NUMBER.SOURCE_SYSTEM = o.SOURCE_SYSTEM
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
from joined
