{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_CONTACT (Opus Partner), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ALTERNATE_EMAIL_ADDRESS, EMAIL_ADDRESS, LANDLINE_NUMBER, MOBILE_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_op__common_contact, the single source_model of sat_common_contact_opus_prtnr.
with
t0_raw as (
    select
        part_id as parent_bk,
        iff(array_size(object_keys(object_construct('EMAIL_2', email_2, 'ALT_EMAIL_ID', alt_email_id))) = 0, null, object_construct_keep_null('EMAIL_2', email_2, 'ALT_EMAIL_ID', alt_email_id)) as alternate_email_address__v,
        nullif(trim(to_varchar(alt_mobile_no)), '') as alternate_mobile_number,
        to_variant(nullif(trim(to_varchar(telephone3)), '')) as landline_number__v,
        nullif(trim(to_varchar(preferred_contact_opt)), '') as preferred_contact_time,
        INC_JOB_UPDATED_AT as ldts,
        'AZBJ_PARTNER_EXTN' as ktag
    from {{ ref('stg_op__azbj_partner_extn') }}
),
t0 as (
    select parent_bk, alternate_mobile_number, preferred_contact_time, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(alternate_mobile_number, preferred_contact_time) desc) = 1
),
t1_raw as (
    select
        partner_id as parent_bk,
        iff(array_size(object_keys(object_construct('EMAIL_ID', email_id, 'SUPP_EMAIL', supp_email))) = 0, null, object_construct_keep_null('EMAIL_ID', email_id, 'SUPP_EMAIL', supp_email)) as email_address__v,
        to_variant(nullif(trim(to_varchar(phone_details)), '')) as landline_number__v,
        iff(array_size(object_keys(object_construct('MOBILE_NO', mobile_no::varchar, 'SUPP_MOBILE', supp_mobile::varchar, 'CONTACT_PERSON_MOB1', contact_person_mob1::varchar, 'CONTACT_PERSON_MOB2', contact_person_mob2::varchar))) = 0, null, object_construct_keep_null('MOBILE_NO', mobile_no::varchar, 'SUPP_MOBILE', supp_mobile::varchar, 'CONTACT_PERSON_MOB1', contact_person_mob1::varchar, 'CONTACT_PERSON_MOB2', contact_person_mob2::varchar)) as mobile_number__v,
        nullif(trim(to_varchar(std_code)), '') as std_code,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CLM_SUPP_EXTN' as ktag
    from {{ ref('stg_op__bjaz_clm_supp_extn') }}
),
t1 as (
    select parent_bk, std_code, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(std_code) desc) = 1
),
t2_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(telephone)), '')) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CTNGY_GC_MEM_DATA' as ktag
    from {{ ref('stg_op__bjaz_ctngy_gc_mem_data') }}
),
t2 as (
    select parent_bk, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t3_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(email_id)), '')) as email_address__v,
        nullif(trim(to_varchar(fax)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(telephone_no)), '')) as landline_number__v,
        to_variant(nullif(trim(to_varchar(mobile_no)), '')) as mobile_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CTNGY_PA_MEM_DTLS' as ktag
    from {{ ref('stg_op__bjaz_ctngy_pa_mem_dtls') }}
),
t3 as (
    select parent_bk, fax_number, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number) desc) = 1
),
t4_raw as (
    select
        hosid as parent_bk,
        to_variant(nullif(trim(to_varchar(email)), '')) as email_address__v,
        nullif(trim(to_varchar(fax_no)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(phone_no)), '')) as landline_number__v,
        nullif(trim(to_varchar(std_code)), '') as std_code,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_HM_HOSPITAL_MASTER' as ktag
    from {{ ref('stg_op__bjaz_hm_hospital_master') }}
),
t4 as (
    select parent_bk, fax_number, std_code, ldts
    from t4_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number, std_code) desc) = 1
),
t5_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(email_id)), '')) as email_address__v,
        to_variant(nullif(trim(to_varchar(phone_no)), '')) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_HM_MEMBER_DTLS' as ktag
    from {{ ref('stg_op__bjaz_hm_member_dtls') }}
),
t5 as (
    select parent_bk, ldts
    from t5_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t6_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(email_id)), '')) as email_address__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_SH_MEM_DTLS_EXTN' as ktag
    from {{ ref('stg_op__bjaz_sh_mem_dtls_extn') }}
),
t6 as (
    select parent_bk, ldts
    from t6_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t7_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(contact)), '')) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'CLM_SUPPLIERS' as ktag
    from {{ ref('stg_op__clm_suppliers') }}
),
t7 as (
    select parent_bk, ldts
    from t7_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t8_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(email)), '')) as email_address__v,
        nullif(trim(to_varchar(fax)), '') as fax_number,
        iff(array_size(object_keys(object_construct('TELEPHONE', telephone, 'TELEPHONE2', telephone2, 'CONTACT1', contact1, 'CONTACT2', contact2))) = 0, null, object_construct_keep_null('TELEPHONE', telephone, 'TELEPHONE2', telephone2, 'CONTACT1', contact1, 'CONTACT2', contact2)) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'CP_PARTNERS' as ktag
    from {{ ref('stg_op__cp_partners') }}
),
t8 as (
    select parent_bk, fax_number, ldts
    from t8_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number) desc) = 1
),
t9_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(mobile_number)), '')) as mobile_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_CKYC_OTP' as ktag
    from {{ ref('stage_kyc__bjaz_t_ckyc_otp') }}
),
t9 as (
    select parent_bk, ldts
    from t9_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t10_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(mobile_number)), '')) as mobile_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_EKYC' as ktag
    from {{ ref('stage_kyc__bjaz_t_ekyc') }}
),
t10 as (
    select parent_bk, ldts
    from t10_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t11_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(mobile_number)), '')) as mobile_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_KYC_DETAILS' as ktag
    from {{ ref('stage_kyc__bjaz_t_kyc_details') }}
),
t11 as (
    select parent_bk, ldts
    from t11_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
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
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t1_raw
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
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t8_raw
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
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t7_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t8_raw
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
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t1_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t3_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t9_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t10_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t11_raw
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
    t0.alternate_mobile_number as alternate_mobile_number,
    coalesce(t3.fax_number, t4.fax_number, t8.fax_number) as fax_number,
    t0.preferred_contact_time as preferred_contact_time,
    coalesce(t1.std_code, t4.std_code) as std_code,
    v_alternate_email_address.alternate_email_address::variant as alternate_email_address,
    v_email_address.email_address::variant as email_address,
    v_landline_number.landline_number::variant as landline_number,
    v_mobile_number.mobile_number::variant as mobile_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'AZBJ_PARTNER_EXTN' end,
        case when t1.parent_bk is not null then 'BJAZ_CLM_SUPP_EXTN' end,
        case when t2.parent_bk is not null then 'BJAZ_CTNGY_GC_MEM_DATA' end,
        case when t3.parent_bk is not null then 'BJAZ_CTNGY_PA_MEM_DTLS' end,
        case when t4.parent_bk is not null then 'BJAZ_HM_HOSPITAL_MASTER' end,
        case when t5.parent_bk is not null then 'BJAZ_HM_MEMBER_DTLS' end,
        case when t6.parent_bk is not null then 'BJAZ_SH_MEM_DTLS_EXTN' end,
        case when t7.parent_bk is not null then 'CLM_SUPPLIERS' end,
        case when t8.parent_bk is not null then 'CP_PARTNERS' end,
        case when t9.parent_bk is not null then 'BJAZ_T_CKYC_OTP' end,
        case when t10.parent_bk is not null then 'BJAZ_T_EKYC' end,
        case when t11.parent_bk is not null then 'BJAZ_T_KYC_DETAILS' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts, t5.ldts, t6.ldts, t7.ldts, t8.ldts, t9.ldts, t10.ldts, t11.ldts) as load_datetime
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
left join v_alternate_email_address on v_alternate_email_address.parent_bk = ak.parent_bk
left join v_email_address on v_email_address.parent_bk = ak.parent_bk
left join v_landline_number on v_landline_number.parent_bk = ak.parent_bk
left join v_mobile_number on v_mobile_number.parent_bk = ak.parent_bk
