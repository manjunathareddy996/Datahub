{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_ADDRESS (Maximus Partner), LOCATION grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ADDRESS): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mp__common_address, the single source_model of sat_common_address_maxi_prtnr.
with
t0_raw as (
    select
        case when coalesce(upper(trim(to_varchar(address1))), upper(trim(to_varchar(address2))), upper(trim(to_varchar(address3))), upper(trim(to_varchar(city))), upper(trim(to_varchar(district))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode))), upper(trim(to_varchar(country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(address1))), ''), coalesce(upper(trim(to_varchar(address2))), ''), coalesce(upper(trim(to_varchar(address3))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(district))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''), coalesce(upper(trim(to_varchar(country))), ''))) end as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(district)), '') as district,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS' as ktag
    from {{ ref('stg_mp__pd_addr') }}
),
t0 as (
    select parent_bk, city, country_name, district, postal_code, state_name, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, district, postal_code, state_name) desc) = 1
),
t1_raw as (
    select
        case when coalesce(upper(trim(to_varchar(land_mark))), upper(trim(to_varchar(area))), upper(trim(to_varchar(post_office))), upper(trim(to_varchar(city))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(land_mark))), ''), coalesce(upper(trim(to_varchar(area))), ''), coalesce(upper(trim(to_varchar(post_office))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''))) end as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(land_mark)), '') as landmark,
        nullif(trim(to_varchar(area)), '') as locality,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(post_office)), '') as post_office_name,
        nullif(trim(to_varchar(state)), '') as state_name,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_party_addr_prop_pv') }}
),
t1 as (
    select parent_bk, city, landmark, locality, postal_code, post_office_name, state_name, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, landmark, locality, postal_code, post_office_name, state_name) desc) = 1
),
t2_raw as (
    select
        case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end as parent_bk,
        nullif(trim(to_varchar(addressee)), '') as care_of_name,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_city_town_village, current_permanent_overseas_address_city_town_village))), '') as city,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_country, country, current_permanent_overseas_address_country))), '') as country_name,
        nullif(trim(to_varchar(correspondence_local_address_district)), '') as district,
        nullif(trim(to_varchar(coalesce(current_permanent_overseas_address_pin_code, local_address_pin_code))), '') as postal_code,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_state, current_permanent_overseas_address_state_ut))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1, our_office_address))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1, our_office_address))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t2 as (
    select parent_bk, care_of_name, city, country_name, district, postal_code, state_name, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(care_of_name, city, country_name, district, postal_code, state_name) desc) = 1
),
t3_raw as (
    select
        case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end as parent_bk,
        nullif(trim(to_varchar(current_permanent_overseas_address_)), '') as full_address_text,
        REC_REFRESH_AT as ldts,
        'pd_prop_sp_pv' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t3 as (
    select parent_bk, full_address_text, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(full_address_text) desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
    union
    select parent_bk from t2
    union
    select parent_bk from t3
),
v_address_rows as (
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t0_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t2_raw
    where parent_bk is not null and address__v is not null
),
v_address as (
    select parent_bk, object_agg(ktag, v) as address
    from (
        select * from v_address_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    t2.care_of_name as care_of_name,
    coalesce(t0.city, t1.city, t2.city) as city,
    coalesce(t0.country_name, t2.country_name) as country_name,
    coalesce(t0.district, t2.district) as district,
    t1.landmark as landmark,
    t1.locality as locality,
    coalesce(t0.postal_code, t1.postal_code, t2.postal_code) as postal_code,
    t1.post_office_name as post_office_name,
    coalesce(t0.state_name, t1.state_name, t2.state_name) as state_name,
    t3.full_address_text as full_address_text,
    v_address.address::variant as address,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS' end,
        case when t1.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t2.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t3.parent_bk is not null then 'pd_prop_sp_pv' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join v_address on v_address.parent_bk = ak.parent_bk
