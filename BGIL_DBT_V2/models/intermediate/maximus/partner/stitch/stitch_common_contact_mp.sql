{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_CONTACT (Maximus Partner), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ALTERNATE_EMAIL_ADDRESS, EMAIL_ADDRESS, LANDLINE_NUMBER, MOBILE_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mp__common_contact, the single source_model of sat_common_contact_maxi_prtnr.
with
t0_raw as (
    select
        foreign_key as parent_bk,
        to_variant(nullif(trim(to_varchar(alternate_email_id)), '')) as alternate_email_address__v,
        to_variant(nullif(trim(to_varchar(email_id)), '')) as email_address__v,
        nullif(trim(to_varchar(fax)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(coalesce(landline_no, phone_no, work_no))), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(mobile_no)), '')) as mobile_number__v,
        nullif(trim(to_varchar(std_code)), '') as std_code,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS' as ktag
    from {{ ref('stg_mp__pd_addr') }}
),
t0 as (
    select parent_bk, fax_number, std_code, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number, std_code) desc) = 1
),
t1_raw as (
    select
        foreign_key as parent_bk,
        nullif(trim(to_varchar(alternate_mob_numberlandline_number)), '') as alternate_mobile_number,
        to_variant(nullif(trim(to_varchar(whatsapp_no)), '')) as mobile_number__v,
        nullif(trim(to_varchar(coalesce(facebook_id, instagram_id, linked_in_id, twitter_id))), '') as socialmediahandle,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_party_addr_prop_pv') }}
),
t1 as (
    select parent_bk, alternate_mobile_number, socialmediahandle, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(alternate_mobile_number, socialmediahandle) desc) = 1
),
t2_raw as (
    select
        foreign_key as parent_bk,
        to_variant(nullif(trim(to_varchar(email_id)), '')) as email_address__v,
        to_variant(nullif(trim(to_varchar(mobile_no)), '')) as mobile_number__v,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_prop_msdp_pv') }}
),
t2 as (
    select parent_bk, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t3_raw as (
    select
        bagic_employee_code as parent_bk,
        nullif(trim(to_varchar(alternate_mob_numberlandline_number)), '') as alternate_mobile_number,
        to_variant(nullif(trim(to_varchar(coalesce(administrator_email_id, billing_persons_email_id, ceo_email_id, finance_officer_email_id, marketing_head_email_id, medical_director_email_id, medical_superintendent_email_id))), '')) as email_address__v,
        to_variant(nullif(trim(to_varchar(coalesce(company_contact, emergency_phone_number_val, landline_no, phone_detailsdfadvocate, phone_detailshcadvocate, phone_detailslawyer, phone_detailsretainer, phone_detailsstadvocate, phone_detailstradvocate, phone_no_1, phone_no_2))), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(coalesce(administrator_mobile_no, billing_persons_mobile_no, ceo_mobile_no, claim_mobile_number, contact_person_mobile_no_1, contact_person_mobile_no_2, finance_officer_mobile_number, marketing_head_mobile_no, medical_director_mobile_no, medical_superintendent_mobile_no, registered_mobile_number))), '')) as mobile_number__v,
        nullif(trim(to_varchar(std_code)), '') as std_code,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t3 as (
    select parent_bk, alternate_mobile_number, std_code, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(alternate_mobile_number, std_code) desc) = 1
),
t4_raw as (
    select
        bagic_employee_code as parent_bk,
        nullif(trim(to_varchar(contact_person_name)), '') as contact_person_name,
        nullif(trim(to_varchar(number_validation_required)), '') as contactverificationrequiredindicator,
        nullif(trim(to_varchar(webaddress)), '') as websiteurl,
        REC_REFRESH_AT as ldts,
        'pd_prop_sp_pv' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t4 as (
    select parent_bk, contact_person_name, contactverificationrequiredindicator, websiteurl, ldts
    from t4_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(contact_person_name, contactverificationrequiredindicator, websiteurl) desc) = 1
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
),
v_alternate_email_address_rows as (
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t0_raw
    where parent_bk is not null and alternate_email_address__v is not null
),
v_alternate_email_address as (
    select parent_bk, object_agg(ktag, v) as alternate_email_address
    from (
        select * from v_alternate_email_address_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_email_address_rows as (
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t0_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t2_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t3_raw
    where parent_bk is not null and email_address__v is not null
),
v_email_address as (
    select parent_bk, object_agg(ktag, v) as email_address
    from (
        select * from v_email_address_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_landline_number_rows as (
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t0_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t3_raw
    where parent_bk is not null and landline_number__v is not null
),
v_landline_number as (
    select parent_bk, object_agg(ktag, v) as landline_number
    from (
        select * from v_landline_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_mobile_number_rows as (
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t0_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t1_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t2_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t3_raw
    where parent_bk is not null and mobile_number__v is not null
),
v_mobile_number as (
    select parent_bk, object_agg(ktag, v) as mobile_number
    from (
        select * from v_mobile_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    coalesce(t1.alternate_mobile_number, t3.alternate_mobile_number) as alternate_mobile_number,
    t0.fax_number as fax_number,
    t1.socialmediahandle as socialmediahandle,
    coalesce(t0.std_code, t3.std_code) as std_code,
    t4.contact_person_name as contact_person_name,
    t4.contactverificationrequiredindicator as contactverificationrequiredindicator,
    t4.websiteurl as websiteurl,
    v_alternate_email_address.alternate_email_address::variant as alternate_email_address,
    v_email_address.email_address::variant as email_address,
    v_landline_number.landline_number::variant as landline_number,
    v_mobile_number.mobile_number::variant as mobile_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS' end,
        case when t1.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t2.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t3.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t4.parent_bk is not null then 'pd_prop_sp_pv' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join t4 on t4.parent_bk = ak.parent_bk
left join v_alternate_email_address on v_alternate_email_address.parent_bk = ak.parent_bk
left join v_email_address on v_email_address.parent_bk = ak.parent_bk
left join v_landline_number on v_landline_number.parent_bk = ak.parent_bk
left join v_mobile_number on v_mobile_number.parent_bk = ak.parent_bk
