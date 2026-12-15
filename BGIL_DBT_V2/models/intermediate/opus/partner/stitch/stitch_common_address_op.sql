{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_ADDRESS (Opus Partner), LOCATION grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ADDRESS): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_op__common_address, the single source_model of sat_common_address_opus_prtnr.
with
t0_raw as (
    select
        add_id as parent_bk,
        nullif(trim(to_varchar(building_name)), '') as building_name,
        nullif(trim(to_varchar(residence_country)), '') as country_name,
        nullif(trim(to_varchar(door_no)), '') as door_number,
        nullif(trim(to_varchar(plot_street_no)), '') as street_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address_line6)), ''), nullif(trim(to_varchar(address_line7)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address_line6)), ''), nullif(trim(to_varchar(address_line7)), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'AZBJ_ADDRESS_EXTN' as ktag
    from {{ ref('stg_op__azbj_address_extn') }}
),
t0 as (
    select parent_bk, building_name, country_name, door_number, street_name, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(building_name, country_name, door_number, street_name) desc) = 1
),
t1_raw as (
    select
        billing_loc as parent_bk,
        nullif(trim(to_varchar(country_code)), '') as country_code,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(billing_state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(parent_co_add_line1)), ''), nullif(trim(to_varchar(parent_co_add_line2)), ''), nullif(trim(to_varchar(parent_co_add_line3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(parent_co_add_line1)), ''), nullif(trim(to_varchar(parent_co_add_line2)), ''), nullif(trim(to_varchar(parent_co_add_line3)), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_CLM_SUPP_EXTN' as ktag
    from {{ ref('stg_op__bjaz_clm_supp_extn') }}
),
t1 as (
    select parent_bk, country_code, country_name, state_name, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(country_code, country_name, state_name) desc) = 1
),
t2_raw as (
    select
        pincode as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(status)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        inc_job_updated_at as ldts,
        'BJAZ_PINCODE' as ktag
    from {{ ref('stg_op__bjaz_pincode') }}
),
t2 as (
    select parent_bk, city, postal_code, state_name, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, postal_code, state_name) desc) = 1
),
t3_raw as (
    select
        pincode as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(state)), '') as state_name,
        inc_job_updated_at as ldts,
        'BJAZ_PINCODE_MASTER' as ktag
    from {{ ref('stg_op__bjaz_pincode_master') }}
),
t3 as (
    select parent_bk, city, state_name, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, state_name) desc) = 1
),
t4_raw as (
    select
        add_id as parent_bk,
        nullif(trim(to_varchar(country_code)), '') as country_code,
        nullif(trim(to_varchar(postcode)), '') as postal_code,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address_line1)), ''), nullif(trim(to_varchar(address_line2)), ''), nullif(trim(to_varchar(address_line3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address_line1)), ''), nullif(trim(to_varchar(address_line2)), ''), nullif(trim(to_varchar(address_line3)), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'CP_ADDRESSES' as ktag
    from {{ ref('stg_op__cp_addresses') }}
),
t4 as (
    select parent_bk, country_code, postal_code, ldts
    from t4_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(country_code, postal_code) desc) = 1
),
t5_raw as (
    select
        case when nullif(upper(trim(to_varchar(address))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(zip_code))), '') is not null then coalesce(nullif(upper(trim(to_varchar(address))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(zip_code))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(zip_code))), '') as postal_code,
        nullif(trim(to_varchar(upper(state))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(upper(address))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(upper(address))), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_M_KYC_DRIVING_LICENCE' as ktag
    from {{ ref('stg_op__bjaz_m_kyc_driving_licence') }}
),
t5 as (
    select parent_bk, postal_code, state_name, ldts
    from t5_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(postal_code, state_name) desc) = 1
),
t6_raw as (
    select
        case when nullif(upper(trim(to_varchar(business_place))), '') is not null then coalesce(nullif(upper(trim(to_varchar(business_place))), ''), '') end as parent_bk,
        to_variant(iff(coalesce(nullif(trim(to_varchar(upper(business_place))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(upper(business_place))), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_M_KYC_GSTN' as ktag
    from {{ ref('stg_op__bjaz_m_kyc_gstn') }}
),
t6 as (
    select parent_bk, ldts
    from t6_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t7_raw as (
    select
        case when nullif(upper(trim(to_varchar(state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(part_name))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(state))), '') as state_name,
        inc_job_updated_at as ldts,
        'BJAZ_M_KYC_VOTER' as ktag
    from {{ ref('stg_op__bjaz_m_kyc_voter') }}
),
t7 as (
    select parent_bk, state_name, ldts
    from t7_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(state_name) desc) = 1
),
t8_raw as (
    select
        case when nullif(upper(trim(to_varchar(corres_city))), '') is not null or nullif(upper(trim(to_varchar(corres_country))), '') is not null or nullif(upper(trim(to_varchar(corres_line1))), '') is not null or nullif(upper(trim(to_varchar(corres_line2))), '') is not null or nullif(upper(trim(to_varchar(corres_line3))), '') is not null or nullif(upper(trim(to_varchar(corres_pin))), '') is not null or nullif(upper(trim(to_varchar(corres_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(corres_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(corres_country))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(corres_city))), '') as city,
        nullif(trim(to_varchar(upper(corres_country))), '') as country_name,
        nullif(trim(to_varchar(upper(corres_pin))), '') as postal_code,
        nullif(trim(to_varchar(upper(corres_state))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(upper(corres_line1))), ''), nullif(trim(to_varchar(upper(corres_line2))), ''), nullif(trim(to_varchar(upper(corres_line3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(upper(corres_line1))), ''), nullif(trim(to_varchar(upper(corres_line2))), ''), nullif(trim(to_varchar(upper(corres_line3))), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_T_CKYC_PERSONAL_DTLS' as ktag
    from {{ ref('stg_op__bjaz_t_ckyc_personal_dtls') }}
),
t8 as (
    select parent_bk, city, country_name, postal_code, state_name, ldts
    from t8_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, postal_code, state_name) desc) = 1
),
t9_raw as (
    select
        case when nullif(upper(trim(to_varchar(juri_city))), '') is not null or nullif(upper(trim(to_varchar(juri_country))), '') is not null or nullif(upper(trim(to_varchar(juri_line1))), '') is not null or nullif(upper(trim(to_varchar(juri_line2))), '') is not null or nullif(upper(trim(to_varchar(juri_line3))), '') is not null or nullif(upper(trim(to_varchar(juri_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(juri_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(juri_country))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(juri_city))), '') as city,
        nullif(trim(to_varchar(upper(juri_country))), '') as country_name,
        nullif(trim(to_varchar(upper(juri_state))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(upper(juri_line1))), ''), nullif(trim(to_varchar(upper(juri_line2))), ''), nullif(trim(to_varchar(upper(juri_line3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(upper(juri_line1))), ''), nullif(trim(to_varchar(upper(juri_line2))), ''), nullif(trim(to_varchar(upper(juri_line3))), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_T_CKYC_PERSONAL_DTLS' as ktag
    from {{ ref('stg_op__bjaz_t_ckyc_personal_dtls') }}
),
t9 as (
    select parent_bk, city, country_name, state_name, ldts
    from t9_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, state_name) desc) = 1
),
t10_raw as (
    select
        case when nullif(upper(trim(to_varchar(perm_city))), '') is not null or nullif(upper(trim(to_varchar(perm_country))), '') is not null or nullif(upper(trim(to_varchar(perm_line1))), '') is not null or nullif(upper(trim(to_varchar(perm_line2))), '') is not null or nullif(upper(trim(to_varchar(perm_line3))), '') is not null or nullif(upper(trim(to_varchar(perm_pin))), '') is not null or nullif(upper(trim(to_varchar(perm_state))), '') is not null then coalesce(nullif(upper(trim(to_varchar(perm_line1))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_line2))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_line3))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_city))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_dist))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_pin))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(perm_country))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(perm_city))), '') as city,
        nullif(trim(to_varchar(upper(perm_country))), '') as country_name,
        nullif(trim(to_varchar(upper(perm_pin))), '') as postal_code,
        nullif(trim(to_varchar(upper(perm_state))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(upper(perm_line1))), ''), nullif(trim(to_varchar(upper(perm_line2))), ''), nullif(trim(to_varchar(upper(perm_line3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(upper(perm_line1))), ''), nullif(trim(to_varchar(upper(perm_line2))), ''), nullif(trim(to_varchar(upper(perm_line3))), '')), ', '))) as address__v,
        inc_job_updated_at as ldts,
        'BJAZ_T_CKYC_PERSONAL_DTLS' as ktag
    from {{ ref('stg_op__bjaz_t_ckyc_personal_dtls') }}
),
t10 as (
    select parent_bk, city, country_name, postal_code, state_name, ldts
    from t10_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, postal_code, state_name) desc) = 1
),
t11_raw as (
    select
        case when nullif(upper(trim(to_varchar(country))), '') is not null or nullif(upper(trim(to_varchar(house_number))), '') is not null or nullif(upper(trim(to_varchar(pin_code))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(street))), '') is not null or nullif(upper(trim(to_varchar(vtc_name))), '') is not null then coalesce(nullif(upper(trim(to_varchar(house_number))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(street))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(landmark))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(location))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(post_office))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(sub_district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(vtc_name))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(country))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(pin_code))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(vtc_name))), '') as city,
        nullif(trim(to_varchar(upper(country))), '') as country_name,
        nullif(trim(to_varchar(upper(house_number))), '') as door_number,
        nullif(trim(to_varchar(upper(pin_code))), '') as postal_code,
        nullif(trim(to_varchar(upper(state))), '') as state_name,
        nullif(trim(to_varchar(upper(street))), '') as street_name,
        inc_job_updated_at as ldts,
        'BJAZ_T_EKYC' as ktag
    from {{ ref('stg_op__bjaz_t_ekyc') }}
),
t11 as (
    select parent_bk, city, country_name, door_number, postal_code, state_name, street_name, ldts
    from t11_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, door_number, postal_code, state_name, street_name) desc) = 1
),
t12_raw as (
    select
        case when nullif(upper(trim(to_varchar(building))), '') is not null or nullif(upper(trim(to_varchar(country_code))), '') is not null or nullif(upper(trim(to_varchar(house_number))), '') is not null or nullif(upper(trim(to_varchar(pin_code))), '') is not null or nullif(upper(trim(to_varchar(state))), '') is not null or nullif(upper(trim(to_varchar(street))), '') is not null then coalesce(nullif(upper(trim(to_varchar(house_number))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(building))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(street))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(location))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(post_office))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(district))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(state))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(pin_code))), ''), '') || '|' || coalesce(nullif(upper(trim(to_varchar(country_code))), ''), '') end as parent_bk,
        nullif(trim(to_varchar(upper(building))), '') as building_name,
        nullif(trim(to_varchar(upper(country_code))), '') as country_code,
        nullif(trim(to_varchar(upper(house_number))), '') as door_number,
        nullif(trim(to_varchar(upper(pin_code))), '') as postal_code,
        nullif(trim(to_varchar(upper(state))), '') as state_name,
        nullif(trim(to_varchar(upper(street))), '') as street_name,
        inc_job_updated_at as ldts,
        'BJAZ_T_KYC_OCR' as ktag
    from {{ ref('stg_op__bjaz_t_kyc_ocr') }}
),
t12 as (
    select parent_bk, building_name, country_code, door_number, postal_code, state_name, street_name, ldts
    from t12_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(building_name, country_code, door_number, postal_code, state_name, street_name) desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
    union
    select parent_bk from t2
    union
    select parent_bk from t3
    union
    select parent_bk from t4
    union
    select parent_bk from t5
    union
    select parent_bk from t6
    union
    select parent_bk from t7
    union
    select parent_bk from t8
    union
    select parent_bk from t9
    union
    select parent_bk from t10
    union
    select parent_bk from t11
    union
    select parent_bk from t12
),
v_address_rows as (
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t0_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t1_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t4_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t5_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t6_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t8_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t9_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t10_raw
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
    coalesce(t0.building_name, t12.building_name) as building_name,
    coalesce(t2.city, t3.city, t8.city, t9.city, t10.city, t11.city) as city,
    coalesce(t1.country_code, t4.country_code, t12.country_code) as country_code,
    coalesce(t0.country_name, t1.country_name, t8.country_name, t9.country_name, t10.country_name, t11.country_name) as country_name,
    coalesce(t0.door_number, t11.door_number, t12.door_number) as door_number,
    coalesce(t2.postal_code, t4.postal_code, t5.postal_code, t8.postal_code, t10.postal_code, t11.postal_code, t12.postal_code) as postal_code,
    coalesce(t1.state_name, t2.state_name, t3.state_name, t5.state_name, t7.state_name, t8.state_name, t9.state_name, t10.state_name, t11.state_name, t12.state_name) as state_name,
    coalesce(t0.street_name, t11.street_name, t12.street_name) as street_name,
    v_address.address::variant as address,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'AZBJ_ADDRESS_EXTN' end,
        case when t1.parent_bk is not null then 'BJAZ_CLM_SUPP_EXTN' end,
        case when t2.parent_bk is not null then 'BJAZ_PINCODE' end,
        case when t3.parent_bk is not null then 'BJAZ_PINCODE_MASTER' end,
        case when t4.parent_bk is not null then 'CP_ADDRESSES' end,
        case when t5.parent_bk is not null then 'BJAZ_M_KYC_DRIVING_LICENCE' end,
        case when t6.parent_bk is not null then 'BJAZ_M_KYC_GSTN' end,
        case when t7.parent_bk is not null then 'BJAZ_M_KYC_VOTER' end,
        case when t8.parent_bk is not null then 'BJAZ_T_CKYC_PERSONAL_DTLS' end,
        case when t9.parent_bk is not null then 'BJAZ_T_CKYC_PERSONAL_DTLS' end,
        case when t10.parent_bk is not null then 'BJAZ_T_CKYC_PERSONAL_DTLS' end,
        case when t11.parent_bk is not null then 'BJAZ_T_EKYC' end,
        case when t12.parent_bk is not null then 'BJAZ_T_KYC_OCR' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts, t5.ldts, t6.ldts, t7.ldts, t8.ldts, t9.ldts, t10.ldts, t11.ldts, t12.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join t4 on t4.parent_bk = ak.parent_bk
left join t5 on t5.parent_bk = ak.parent_bk
left join t6 on t6.parent_bk = ak.parent_bk
left join t7 on t7.parent_bk = ak.parent_bk
left join t8 on t8.parent_bk = ak.parent_bk
left join t9 on t9.parent_bk = ak.parent_bk
left join t10 on t10.parent_bk = ak.parent_bk
left join t11 on t11.parent_bk = ak.parent_bk
left join t12 on t12.parent_bk = ak.parent_bk
left join v_address on v_address.parent_bk = ak.parent_bk
