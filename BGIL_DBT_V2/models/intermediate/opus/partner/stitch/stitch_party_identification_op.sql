{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTIFICATION (Opus Partner), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (AADHAAR_NUMBER, GSTIN, PAN_NUMBER, PASSPORT_NUMBER, VOTER_ID_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_op__party_identification, the single source_model of sat_party_identification_opus_prtnr.
with
t0_raw as (
    select
        part_id as parent_bk,
        nullif(trim(to_varchar(eia_no)), '') as eia_number,
        nullif(trim(to_varchar(unique_id)), '') as identification_number,
        INC_JOB_UPDATED_AT as ldts,
        'AZBJ_PARTNER_EXTN' as ktag
    from {{ ref('stg_op__azbj_partner_extn') }}
),
t0 as (
    select parent_bk, eia_number, identification_number, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(eia_number, identification_number) desc) = 1
),
t1_raw as (
    select
        partner_id as parent_bk,
        nullif(trim(to_varchar(taxpayer_type)), '') as gst_taxpayer_type,
        to_variant(nullif(trim(to_varchar(pan_no)), '')) as pan_number__v,
        nullif(trim(to_varchar(tan_number)), '') as tan_number,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CLM_SUPP_EXTN' as ktag
    from {{ ref('stg_op__bjaz_clm_supp_extn') }}
),
t1 as (
    select parent_bk, gst_taxpayer_type, tan_number, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(gst_taxpayer_type, tan_number) desc) = 1
),
t2_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(passportno)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CTNGY_FF_DTLS_EXTN' as ktag
    from {{ ref('stg_op__bjaz_ctngy_ff_dtls_extn') }}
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
        to_variant(nullif(trim(to_varchar(aadhar_card_no)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(eia_no)), '') as eia_number,
        nullif(trim(to_varchar(member_ref_number)), '') as identification_number,
        to_variant(nullif(trim(to_varchar(pan_card_no)), '')) as pan_number__v,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_CTNGY_PA_MEM_DTLS' as ktag
    from {{ ref('stg_op__bjaz_ctngy_pa_mem_dtls') }}
),
t3 as (
    select parent_bk, eia_number, identification_number, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(eia_number, identification_number) desc) = 1
),
t4_raw as (
    select
        partner_id as parent_bk,
        nullif(trim(to_varchar(age_proof)), '') as age_proof_type,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_EC_MEM_DTLS_EXTN' as ktag
    from {{ ref('stg_op__bjaz_ec_mem_dtls_extn') }}
),
t4 as (
    select parent_bk, age_proof_type, ldts
    from t4_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(age_proof_type) desc) = 1
),
t5_raw as (
    select
        partner_id as parent_bk,
        nullif(trim(to_varchar(age_proof_flag)), '') as age_proof_type,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_HCF_MEMBER_DTLS' as ktag
    from {{ ref('stg_op__bjaz_hcf_member_dtls') }}
),
t5 as (
    select parent_bk, age_proof_type, ldts
    from t5_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(age_proof_type) desc) = 1
),
t6_raw as (
    select
        partner_id as parent_bk,
        nullif(trim(to_varchar(age_proof_yn)), '') as age_proof_type,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_HLT_ENSURE_MEM_DTLS' as ktag
    from {{ ref('stg_op__bjaz_hlt_ensure_mem_dtls') }}
),
t6 as (
    select parent_bk, age_proof_type, ldts
    from t6_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(age_proof_type) desc) = 1
),
t7_raw as (
    select
        hosid as parent_bk,
        nullif(trim(to_varchar(hospital_no)), '') as identification_number,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_HM_HOSPITAL_MASTER' as ktag
    from {{ ref('stg_op__bjaz_hm_hospital_master') }}
),
t7 as (
    select parent_bk, identification_number, ldts
    from t7_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_number) desc) = 1
),
t8_raw as (
    select
        intermediary_id as parent_bk,
        to_variant(nullif(trim(to_varchar(gst_no)), '')) as gstin__v,
        nullif(trim(to_varchar(gst_status)), '') as gst_registration_status,
        to_variant(nullif(trim(to_varchar(pan_number)), '')) as pan_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_INTERMEDIARY' as ktag
    from {{ ref('stg_op__bjaz_intermediary') }}
),
t8 as (
    select parent_bk, gst_registration_status, ldts
    from t8_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(gst_registration_status) desc) = 1
),
t9_raw as (
    select
        partner_id as parent_bk,
        to_variant(nullif(trim(to_varchar(passportno)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_STARPKG_FF_DTLS' as ktag
    from {{ ref('stg_op__bjaz_starpkg_ff_dtls') }}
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
        nullif(trim(to_varchar(tax_id)), '') as identification_number,
        nullif(trim(to_varchar(vat_number)), '') as vatregistrationnumber,
        INC_JOB_UPDATED_AT as ldts,
        'CP_PARTNERS' as ktag
    from {{ ref('stg_op__cp_partners') }}
),
t10 as (
    select parent_bk, identification_number, vatregistrationnumber, ldts
    from t10_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_number, vatregistrationnumber) desc) = 1
),
t11_raw as (
    select
        part_id as parent_bk,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_M_KYC_DRIVING_LICENCE' as ktag
    from {{ ref('stage_kyc__bjaz_m_kyc_driving_licence') }}
),
t11 as (
    select parent_bk, ldts
    from t11_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t12_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(gstin_number)), '')) as gstin__v,
        nullif(trim(to_varchar(gstin_status)), '') as gst_registration_status,
        nullif(trim(to_varchar(taxpayer_type)), '') as gst_taxpayer_type,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_M_KYC_GSTN' as ktag
    from {{ ref('stage_kyc__bjaz_m_kyc_gstn') }}
),
t12 as (
    select parent_bk, gst_registration_status, gst_taxpayer_type, ldts
    from t12_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(gst_registration_status, gst_taxpayer_type) desc) = 1
),
t13_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(pan_number)), '')) as pan_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_M_KYC_PAN' as ktag
    from {{ ref('stage_kyc__bjaz_m_kyc_pan') }}
),
t13 as (
    select parent_bk, ldts
    from t13_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t14_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_M_KYC_PASSPORT' as ktag
    from {{ ref('stage_kyc__bjaz_m_kyc_passport') }}
),
t14 as (
    select parent_bk, ldts
    from t14_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t15_raw as (
    select
        part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(voter_number)), '')) as voter_id_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_M_KYC_VOTER' as ktag
    from {{ ref('stage_kyc__bjaz_m_kyc_voter') }}
),
t15 as (
    select parent_bk, ldts
    from t15_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t16_raw as (
    select
        part_id as parent_bk,
        nullif(trim(to_varchar(input)), '') as identification_number,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_CKYC_OTP' as ktag
    from {{ ref('stage_kyc__bjaz_t_ckyc_otp') }}
),
t16 as (
    select parent_bk, identification_number, ldts
    from t16_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_number) desc) = 1
),
t17_raw as (
    select
        part_id as parent_bk,
        nullif(trim(to_varchar(search_input)), '') as identification_number,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_KYC_INCOMING' as ktag
    from {{ ref('stage_kyc__bjaz_t_kyc_incoming') }}
),
t17 as (
    select parent_bk, identification_number, ldts
    from t17_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_number) desc) = 1
),
t18_raw as (
    select
        part_id as parent_bk,
        nullif(trim(to_varchar(input)), '') as identification_number,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_T_KYC_NAME_MATCH' as ktag
    from {{ ref('stage_kyc__bjaz_t_kyc_name_match') }}
),
t18 as (
    select parent_bk, identification_number, ldts
    from t18_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_number) desc) = 1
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
    union
    select parent_bk from t13
    union
    select parent_bk from t14
    union
    select parent_bk from t15
    union
    select parent_bk from t16
    union
    select parent_bk from t17
    union
    select parent_bk from t18
),
v_aadhaar_number_rows as (
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t3_raw
    where parent_bk is not null and aadhaar_number__v is not null
),
v_aadhaar_number as (
    select parent_bk, object_agg(ktag, v) as aadhaar_number
    from (
        select * from v_aadhaar_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_gstin_rows as (
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t8_raw
    where parent_bk is not null and gstin__v is not null
    union all
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t12_raw
    where parent_bk is not null and gstin__v is not null
),
v_gstin as (
    select parent_bk, object_agg(ktag, v) as gstin
    from (
        select * from v_gstin_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_pan_number_rows as (
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t1_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t3_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t8_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t13_raw
    where parent_bk is not null and pan_number__v is not null
),
v_pan_number as (
    select parent_bk, object_agg(ktag, v) as pan_number
    from (
        select * from v_pan_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_passport_number_rows as (
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t2_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t3_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t9_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t14_raw
    where parent_bk is not null and passport_number__v is not null
),
v_passport_number as (
    select parent_bk, object_agg(ktag, v) as passport_number
    from (
        select * from v_passport_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_voter_id_number_rows as (
    select parent_bk, ktag, to_variant(voter_id_number__v) as v, ldts from t15_raw
    where parent_bk is not null and voter_id_number__v is not null
),
v_voter_id_number as (
    select parent_bk, object_agg(ktag, v) as voter_id_number
    from (
        select * from v_voter_id_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    coalesce(t4.age_proof_type, t5.age_proof_type, t6.age_proof_type) as age_proof_type,
    coalesce(t0.eia_number, t3.eia_number) as eia_number,
    coalesce(t8.gst_registration_status, t12.gst_registration_status) as gst_registration_status,
    coalesce(t1.gst_taxpayer_type, t12.gst_taxpayer_type) as gst_taxpayer_type,
    coalesce(t0.identification_number, t3.identification_number, t7.identification_number, t10.identification_number, t16.identification_number, t17.identification_number, t18.identification_number) as identification_number,
    t1.tan_number as tan_number,
    t10.vatregistrationnumber as vatregistrationnumber,
    v_aadhaar_number.aadhaar_number::variant as aadhaar_number,
    v_gstin.gstin::variant as gstin,
    v_pan_number.pan_number::variant as pan_number,
    v_passport_number.passport_number::variant as passport_number,
    v_voter_id_number.voter_id_number::variant as voter_id_number,
    cast(null as variant) as ckycnumber,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'AZBJ_PARTNER_EXTN' end,
        case when t1.parent_bk is not null then 'BJAZ_CLM_SUPP_EXTN' end,
        case when t2.parent_bk is not null then 'BJAZ_CTNGY_FF_DTLS_EXTN' end,
        case when t3.parent_bk is not null then 'BJAZ_CTNGY_PA_MEM_DTLS' end,
        case when t4.parent_bk is not null then 'BJAZ_EC_MEM_DTLS_EXTN' end,
        case when t5.parent_bk is not null then 'BJAZ_HCF_MEMBER_DTLS' end,
        case when t6.parent_bk is not null then 'BJAZ_HLT_ENSURE_MEM_DTLS' end,
        case when t7.parent_bk is not null then 'BJAZ_HM_HOSPITAL_MASTER' end,
        case when t8.parent_bk is not null then 'BJAZ_INTERMEDIARY' end,
        case when t9.parent_bk is not null then 'BJAZ_STARPKG_FF_DTLS' end,
        case when t10.parent_bk is not null then 'CP_PARTNERS' end,
        case when t11.parent_bk is not null then 'BJAZ_M_KYC_DRIVING_LICENCE' end,
        case when t12.parent_bk is not null then 'BJAZ_M_KYC_GSTN' end,
        case when t13.parent_bk is not null then 'BJAZ_M_KYC_PAN' end,
        case when t14.parent_bk is not null then 'BJAZ_M_KYC_PASSPORT' end,
        case when t15.parent_bk is not null then 'BJAZ_M_KYC_VOTER' end,
        case when t16.parent_bk is not null then 'BJAZ_T_CKYC_OTP' end,
        case when t17.parent_bk is not null then 'BJAZ_T_KYC_INCOMING' end,
        case when t18.parent_bk is not null then 'BJAZ_T_KYC_NAME_MATCH' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts, t5.ldts, t6.ldts, t7.ldts, t8.ldts, t9.ldts, t10.ldts, t11.ldts, t12.ldts, t13.ldts, t14.ldts, t15.ldts, t16.ldts, t17.ldts, t18.ldts) as load_datetime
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
left join t13 on t13.parent_bk = ak.parent_bk
left join t14 on t14.parent_bk = ak.parent_bk
left join t15 on t15.parent_bk = ak.parent_bk
left join t16 on t16.parent_bk = ak.parent_bk
left join t17 on t17.parent_bk = ak.parent_bk
left join t18 on t18.parent_bk = ak.parent_bk
left join v_aadhaar_number on v_aadhaar_number.parent_bk = ak.parent_bk
left join v_gstin on v_gstin.parent_bk = ak.parent_bk
left join v_pan_number on v_pan_number.parent_bk = ak.parent_bk
left join v_passport_number on v_passport_number.parent_bk = ak.parent_bk
left join v_voter_id_number on v_voter_id_number.parent_bk = ak.parent_bk
