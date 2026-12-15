{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_ADDRESS (Opus Travel), LOCATION grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_ot__common_address, the single source_model of sat_common_address_opus_trv.
with
t0_raw as (
    select
        coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(subareacity, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') as parent_bk,
        nullif(trim(to_varchar(building)), '') as building_name,
        nullif(trim(to_varchar(subareacity)), '') as city,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        nullif(trim(to_varchar(streetname)), '') as street_name,
        inc_job_updated_at as ldts,
        'BJAZ_TRV_LOADER_DATA' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_data') }}
),
t0 as (
    select parent_bk, building_name, city, postal_code, state_name, street_name, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(building_name, city, postal_code, state_name, street_name) desc) = 1
),
t1_raw as (
    select
        coalesce(building, '') || '|' || coalesce(streetname, '') || '|' || coalesce(city, '') || '|' || coalesce(state, '') || '|' || coalesce(pincode, '') || '|' || coalesce(country, '') as parent_bk,
        nullif(trim(to_varchar(building)), '') as building_name,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        nullif(trim(to_varchar(streetname)), '') as street_name,
        inc_job_updated_at as ldts,
        'BJAZ_TRV_LOADER_LOG_TABLE' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_log_table') }}
),
t1 as (
    select parent_bk, building_name, city, country_name, postal_code, state_name, street_name, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(building_name, city, country_name, postal_code, state_name, street_name) desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
)
select
    ak.parent_bk,
    coalesce(t0.building_name, t1.building_name) as building_name,
    coalesce(t0.city, t1.city) as city,
    t1.country_name as country_name,
    coalesce(t0.postal_code, t1.postal_code) as postal_code,
    coalesce(t0.state_name, t1.state_name) as state_name,
    coalesce(t0.street_name, t1.street_name) as street_name,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BJAZ_TRV_LOADER_DATA' end,
        case when t1.parent_bk is not null then 'BJAZ_TRV_LOADER_LOG_TABLE' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
