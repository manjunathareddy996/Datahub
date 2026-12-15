{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_CONTACT (Maximus Travel), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ALTERNATE_EMAIL_ADDRESS, EMAIL_ADDRESS, LANDLINE_NUMBER, MOBILE_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mt__common_contact, the single source_model of sat_common_contact_maxi_trv.
with
t0_raw as (
    select
        PARTY_BK__CLAIMANT_CUSTOMER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__clm_clmd_clmap_pv__sat_common_contact') }}
),
t0 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t0_raw
    where parent_bk is not null
    group by parent_bk
),
t1_raw as (
    select
        nullif(trim(case when nullif(trim(hospital_id),'') is not null then 'PROVIDER:' || nullif(trim(hospital_id), '') end),'') as parent_bk,
        to_variant(nullif(trim(to_varchar(hospital_contact_no)), '')) as landline_number__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW_' || ('LANDLINE_HOSPITAL') as ktag
    from {{ ref('resolved_mt__clm_clmd_clmrsk_rska_properties_pv') }}
),
t1 as (
    select
        parent_bk,
        max(ldts) as ldts
    from t1_raw
    where parent_bk is not null
    group by parent_bk
),
t2_raw as (
    select
        PARTY_BK__INSURED_MEMBER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_ins_mbr_pa__sat_common_contact') }}
),
t2 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t2_raw
    where parent_bk is not null
    group by parent_bk
),
t3_raw as (
    select
        PARTY_BK__INSURED_MEMBER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_ins_mbr_pa_address_prop_pv__sat_common_contact') }}
),
t3 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t3_raw
    where parent_bk is not null
    group by parent_bk
),
t4_raw as (
    select
        PARTY_BK__INSURED_MEMBER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_ins_mbr_pp_sp_pv__sat_common_contact') }}
),
t4 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t4_raw
    where parent_bk is not null
    group by parent_bk
),
t5_raw as (
    select
        PARTY_BK__PROPOSER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_prp_pa__sat_common_contact') }}
),
t5 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t5_raw
    where parent_bk is not null
    group by parent_bk
),
t6_raw as (
    select
        PARTY_BK__PROPOSER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_prp_pa_address_prop_pv__sat_common_contact') }}
),
t6 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t6_raw
    where parent_bk is not null
    group by parent_bk
),
t7_raw as (
    select
        PARTY_BK__PROPOSER as parent_bk,
        to_variant(nullif(trim(to_varchar(ALTERNATE_EMAIL_ADDRESS)), '')) as alternate_email_address__v,
        nullif(trim(to_varchar(ALTERNATE_MOBILE_NUMBER)), '') as alternate_mobile_number,
        nullif(trim(to_varchar(CONTACT_POINT_USAGE)), '') as contact_point_usage,
        to_variant(nullif(trim(to_varchar(EMAIL_ADDRESS)), '')) as email_address__v,
        nullif(trim(to_varchar(FAX_NUMBER)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(LANDLINE_NUMBER)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(MOBILE_NUMBER)), '')) as mobile_number__v,
        nullif(trim(to_varchar(SOCIAL_MEDIA_HANDLE)), '') as socialmediahandle,
        nullif(trim(to_varchar(STD_CODE)), '') as std_code,
        REC_REFRESH_AT as ldts,
        record_source || '_' || CONTACT_POINT_TYPE as ktag
    from {{ ref('up_mt__uwr_pol_prp_pp_sp_pv__sat_common_contact') }}
),
t7 as (
    select
        parent_bk,
        max(alternate_mobile_number) as alternate_mobile_number,
        max(contact_point_usage) as contact_point_usage,
        max(fax_number) as fax_number,
        max(socialmediahandle) as socialmediahandle,
        max(std_code) as std_code,
        max(ldts) as ldts
    from t7_raw
    where parent_bk is not null
    group by parent_bk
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
),
v_alternate_email_address_rows as (
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t0_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t2_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t3_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t4_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t5_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t6_raw
    where parent_bk is not null and alternate_email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(alternate_email_address__v) as v, ldts from t7_raw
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
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t4_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t5_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t6_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t7_raw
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
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t1_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t2_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t3_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t4_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t5_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t6_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t7_raw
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
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t2_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t3_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t4_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t5_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t6_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t7_raw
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
    coalesce(t0.alternate_mobile_number, t2.alternate_mobile_number, t3.alternate_mobile_number, t4.alternate_mobile_number, t5.alternate_mobile_number, t6.alternate_mobile_number, t7.alternate_mobile_number) as alternate_mobile_number,
    coalesce(t0.contact_point_usage, t2.contact_point_usage, t3.contact_point_usage, t4.contact_point_usage, t5.contact_point_usage, t6.contact_point_usage, t7.contact_point_usage) as contact_point_usage,
    coalesce(t0.fax_number, t2.fax_number, t3.fax_number, t4.fax_number, t5.fax_number, t6.fax_number, t7.fax_number) as fax_number,
    coalesce(t0.socialmediahandle, t2.socialmediahandle, t3.socialmediahandle, t4.socialmediahandle, t5.socialmediahandle, t6.socialmediahandle, t7.socialmediahandle) as socialmediahandle,
    coalesce(t0.std_code, t2.std_code, t3.std_code, t4.std_code, t5.std_code, t6.std_code, t7.std_code) as std_code,
    v_alternate_email_address.alternate_email_address::variant as alternate_email_address,
    v_email_address.email_address::variant as email_address,
    v_landline_number.landline_number::variant as landline_number,
    v_mobile_number.mobile_number::variant as mobile_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW' end,
        case when t1.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW' end,
        case when t2.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS' end,
        case when t3.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t4.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t5.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS' end,
        case when t6.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t7.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts, t5.ldts, t6.ldts, t7.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join t4 on t4.parent_bk = ak.parent_bk
left join t5 on t5.parent_bk = ak.parent_bk
left join t6 on t6.parent_bk = ak.parent_bk
left join t7 on t7.parent_bk = ak.parent_bk
left join v_alternate_email_address on v_alternate_email_address.parent_bk = ak.parent_bk
left join v_email_address on v_email_address.parent_bk = ak.parent_bk
left join v_landline_number on v_landline_number.parent_bk = ak.parent_bk
left join v_mobile_number on v_mobile_number.parent_bk = ak.parent_bk
