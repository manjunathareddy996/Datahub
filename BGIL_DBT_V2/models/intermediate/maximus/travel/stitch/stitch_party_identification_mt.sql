{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTIFICATION (Maximus Travel), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (AADHAAR_NUMBER, CKYCNUMBER, GSTIN, PAN_NUMBER, PASSPORT_NUMBER, VOTER_ID_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mt__party_identification, the single source_model of sat_party_identification_maxi_trv.
with
t0_raw as (
    select
        PARTY_BK__CLAIMANT_CUSTOMER as parent_bk,
        to_variant(nullif(trim(to_varchar(AADHAAR_NUMBER)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(AADHAAR_VERIFICATION_STATUS)), '') as aadhaar_verification_status,
        nullif(trim(to_varchar(AGE_PROOF_TYPE)), '') as age_proof_type,
        nullif(trim(to_varchar(CIN_NUMBER)), '') as cin_number,
        to_variant(nullif(trim(to_varchar(CKYC_NUMBER)), '')) as ckycnumber__v,
        nullif(trim(to_varchar(DRIVING_LICENCE_EXPIRY_DATE)), '') as driving_licence_expiry_date,
        nullif(trim(to_varchar(DRIVING_LICENCE_NUMBER)), '') as driving_licence_number,
        nullif(trim(to_varchar(EIA_NUMBER)), '') as eia_number,
        to_variant(nullif(trim(to_varchar(GSTIN)), '')) as gstin__v,
        nullif(trim(to_varchar(GST_REGISTRATION_STATUS)), '') as gst_registration_status,
        nullif(trim(to_varchar(GST_TAXPAYER_TYPE)), '') as gst_taxpayer_type,
        nullif(trim(to_varchar(IDENTIFICATION_EXPIRY_DATE)), '') as identification_expiry_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUE_DATE)), '') as identification_issue_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUING_AUTHORITY)), '') as identification_issuing_authority,
        nullif(trim(to_varchar(IDENTIFICATION_NUMBER)), '') as identification_number,
        nullif(trim(to_varchar(IDENTIFICATION_VERIFIED_INDICATOR)), '') as identification_verified_indicator,
        nullif(trim(to_varchar(INSURANCE_REPOSITORY_NAME)), '') as insurancerepositoryname,
        nullif(trim(to_varchar(NREGA_CARD_NUMBER)), '') as nrega_card_number,
        nullif(trim(to_varchar(OVD_CATEGORY)), '') as ovd_category,
        to_variant(nullif(trim(to_varchar(PAN_NUMBER)), '')) as pan_number__v,
        nullif(trim(to_varchar(PAN_VERIFICATION_STATUS)), '') as pan_verification_status,
        nullif(trim(to_varchar(PASSPORT_EXPIRY_DATE)), '')::timestamp_ntz as passportexpirydate,
        to_variant(nullif(trim(to_varchar(PASSPORT_NUMBER)), '')) as passport_number__v,
        nullif(trim(to_varchar(TAN_NUMBER)), '') as tan_number,
        to_variant(nullif(trim(to_varchar(VOTER_ID_NUMBER)), '')) as voter_id_number__v,
        REC_REFRESH_AT as ldts,
        record_source || '_' || IDENTIFICATION_TYPE_CODE as ktag
    from {{ ref('up_mt__clm_clmd_clmap_pv__sat_party_identification') }}
),
t0 as (
    select
        parent_bk,
        max(aadhaar_verification_status) as aadhaar_verification_status,
        max(age_proof_type) as age_proof_type,
        max(cin_number) as cin_number,
        max(driving_licence_expiry_date) as driving_licence_expiry_date,
        max(driving_licence_number) as driving_licence_number,
        max(eia_number) as eia_number,
        max(gst_registration_status) as gst_registration_status,
        max(gst_taxpayer_type) as gst_taxpayer_type,
        max(identification_expiry_date) as identification_expiry_date,
        max(identification_issue_date) as identification_issue_date,
        max(identification_issuing_authority) as identification_issuing_authority,
        max(identification_number) as identification_number,
        max(identification_verified_indicator) as identification_verified_indicator,
        max(insurancerepositoryname) as insurancerepositoryname,
        max(nrega_card_number) as nrega_card_number,
        max(ovd_category) as ovd_category,
        max(pan_verification_status) as pan_verification_status,
        max(passportexpirydate) as passportexpirydate,
        max(tan_number) as tan_number,
        max(ldts) as ldts
    from t0_raw
    where parent_bk is not null
    group by parent_bk
),
t1_raw as (
    select
        nullif(trim(case when nullif(trim(partycode),'') is not null then nullif(trim(partycode), '') end),'') as parent_bk,
        nullif(trim(to_varchar(nif)), '') as identification_number,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PARTY_' || ('NIF') as ktag
    from {{ ref('resolved_mt__clm_clmd_clmpty') }}
),
t1 as (
    select
        parent_bk,
        max(identification_number) as identification_number,
        max(ldts) as ldts
    from t1_raw
    where parent_bk is not null
    group by parent_bk
),
t2_raw as (
    select
        nullif(trim(case when nullif(trim(partycode),'') is not null then nullif(trim(partycode), '') end),'') as parent_bk,
        nullif(trim(to_varchar(nif)), '') as identification_number,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_PARTY_' || ('NIF') as ktag
    from {{ ref('resolved_mt__clm_clmd_clmrsk_party') }}
),
t2 as (
    select
        parent_bk,
        max(identification_number) as identification_number,
        max(ldts) as ldts
    from t2_raw
    where parent_bk is not null
    group by parent_bk
),
t3_raw as (
    select
        nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party_code), '') end),'') as parent_bk,
        to_variant(nullif(trim(to_varchar(coalesce(pan_no, tds_pan_number))), '')) as pan_number__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW_' || ('PAN') as ktag
    from {{ ref('resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
),
t3 as (
    select
        parent_bk,
        max(ldts) as ldts
    from t3_raw
    where parent_bk is not null
    group by parent_bk
),
t4_raw as (
    select
        nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'') as parent_bk,
        nullif(trim(to_varchar(passport_issue_date)), '') as identification_issue_date,
        nullif(trim(to_varchar(passport_expiry_date)), '')::timestamp_ntz as passportexpirydate,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW_' || ('PASSPORT') as ktag
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pp_msp_msd_prop_pv') }}
),
t4 as (
    select
        parent_bk,
        max(identification_issue_date) as identification_issue_date,
        max(passportexpirydate) as passportexpirydate,
        max(ldts) as ldts
    from t4_raw
    where parent_bk is not null
    group by parent_bk
),
t5_raw as (
    select
        PARTY_BK__INSURED_MEMBER as parent_bk,
        to_variant(nullif(trim(to_varchar(AADHAAR_NUMBER)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(AADHAAR_VERIFICATION_STATUS)), '') as aadhaar_verification_status,
        nullif(trim(to_varchar(AGE_PROOF_TYPE)), '') as age_proof_type,
        nullif(trim(to_varchar(CIN_NUMBER)), '') as cin_number,
        to_variant(nullif(trim(to_varchar(CKYC_NUMBER)), '')) as ckycnumber__v,
        nullif(trim(to_varchar(DRIVING_LICENCE_EXPIRY_DATE)), '') as driving_licence_expiry_date,
        nullif(trim(to_varchar(DRIVING_LICENCE_NUMBER)), '') as driving_licence_number,
        nullif(trim(to_varchar(EIA_NUMBER)), '') as eia_number,
        to_variant(nullif(trim(to_varchar(GSTIN)), '')) as gstin__v,
        nullif(trim(to_varchar(GST_REGISTRATION_STATUS)), '') as gst_registration_status,
        nullif(trim(to_varchar(GST_TAXPAYER_TYPE)), '') as gst_taxpayer_type,
        nullif(trim(to_varchar(IDENTIFICATION_EXPIRY_DATE)), '') as identification_expiry_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUE_DATE)), '') as identification_issue_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUING_AUTHORITY)), '') as identification_issuing_authority,
        nullif(trim(to_varchar(IDENTIFICATION_NUMBER)), '') as identification_number,
        nullif(trim(to_varchar(IDENTIFICATION_VERIFIED_INDICATOR)), '') as identification_verified_indicator,
        nullif(trim(to_varchar(INSURANCE_REPOSITORY_NAME)), '') as insurancerepositoryname,
        nullif(trim(to_varchar(NREGA_CARD_NUMBER)), '') as nrega_card_number,
        nullif(trim(to_varchar(OVD_CATEGORY)), '') as ovd_category,
        to_variant(nullif(trim(to_varchar(PAN_NUMBER)), '')) as pan_number__v,
        nullif(trim(to_varchar(PAN_VERIFICATION_STATUS)), '') as pan_verification_status,
        nullif(trim(to_varchar(PASSPORT_EXPIRY_DATE)), '')::timestamp_ntz as passportexpirydate,
        to_variant(nullif(trim(to_varchar(PASSPORT_NUMBER)), '')) as passport_number__v,
        nullif(trim(to_varchar(TAN_NUMBER)), '') as tan_number,
        to_variant(nullif(trim(to_varchar(VOTER_ID_NUMBER)), '')) as voter_id_number__v,
        REC_REFRESH_AT as ldts,
        record_source || '_' || IDENTIFICATION_TYPE_CODE as ktag
    from {{ ref('up_mt__uwr_pol_ins_mbr_pp_sp_pv__sat_party_identification') }}
),
t5 as (
    select
        parent_bk,
        max(aadhaar_verification_status) as aadhaar_verification_status,
        max(age_proof_type) as age_proof_type,
        max(cin_number) as cin_number,
        max(driving_licence_expiry_date) as driving_licence_expiry_date,
        max(driving_licence_number) as driving_licence_number,
        max(eia_number) as eia_number,
        max(gst_registration_status) as gst_registration_status,
        max(gst_taxpayer_type) as gst_taxpayer_type,
        max(identification_expiry_date) as identification_expiry_date,
        max(identification_issue_date) as identification_issue_date,
        max(identification_issuing_authority) as identification_issuing_authority,
        max(identification_number) as identification_number,
        max(identification_verified_indicator) as identification_verified_indicator,
        max(insurancerepositoryname) as insurancerepositoryname,
        max(nrega_card_number) as nrega_card_number,
        max(ovd_category) as ovd_category,
        max(pan_verification_status) as pan_verification_status,
        max(passportexpirydate) as passportexpirydate,
        max(tan_number) as tan_number,
        max(ldts) as ldts
    from t5_raw
    where parent_bk is not null
    group by parent_bk
),
t6_raw as (
    select
        nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'') as parent_bk,
        nullif(trim(to_varchar(passport_issue_date)), '') as identification_issue_date,
        nullif(trim(to_varchar(passport_expiry_date)), '')::timestamp_ntz as passportexpirydate,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW_' || ('PASSPORT') as ktag
    from {{ ref('resolved_mt__uwr_pol_prp_pp_msp_msd_prop_pv') }}
),
t6 as (
    select
        parent_bk,
        max(identification_issue_date) as identification_issue_date,
        max(passportexpirydate) as passportexpirydate,
        max(ldts) as ldts
    from t6_raw
    where parent_bk is not null
    group by parent_bk
),
t7_raw as (
    select
        PARTY_BK__PROPOSER as parent_bk,
        to_variant(nullif(trim(to_varchar(AADHAAR_NUMBER)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(AADHAAR_VERIFICATION_STATUS)), '') as aadhaar_verification_status,
        nullif(trim(to_varchar(AGE_PROOF_TYPE)), '') as age_proof_type,
        nullif(trim(to_varchar(CIN_NUMBER)), '') as cin_number,
        to_variant(nullif(trim(to_varchar(CKYC_NUMBER)), '')) as ckycnumber__v,
        nullif(trim(to_varchar(DRIVING_LICENCE_EXPIRY_DATE)), '') as driving_licence_expiry_date,
        nullif(trim(to_varchar(DRIVING_LICENCE_NUMBER)), '') as driving_licence_number,
        nullif(trim(to_varchar(EIA_NUMBER)), '') as eia_number,
        to_variant(nullif(trim(to_varchar(GSTIN)), '')) as gstin__v,
        nullif(trim(to_varchar(GST_REGISTRATION_STATUS)), '') as gst_registration_status,
        nullif(trim(to_varchar(GST_TAXPAYER_TYPE)), '') as gst_taxpayer_type,
        nullif(trim(to_varchar(IDENTIFICATION_EXPIRY_DATE)), '') as identification_expiry_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUE_DATE)), '') as identification_issue_date,
        nullif(trim(to_varchar(IDENTIFICATION_ISSUING_AUTHORITY)), '') as identification_issuing_authority,
        nullif(trim(to_varchar(IDENTIFICATION_NUMBER)), '') as identification_number,
        nullif(trim(to_varchar(IDENTIFICATION_VERIFIED_INDICATOR)), '') as identification_verified_indicator,
        nullif(trim(to_varchar(INSURANCE_REPOSITORY_NAME)), '') as insurancerepositoryname,
        nullif(trim(to_varchar(NREGA_CARD_NUMBER)), '') as nrega_card_number,
        nullif(trim(to_varchar(OVD_CATEGORY)), '') as ovd_category,
        to_variant(nullif(trim(to_varchar(PAN_NUMBER)), '')) as pan_number__v,
        nullif(trim(to_varchar(PAN_VERIFICATION_STATUS)), '') as pan_verification_status,
        nullif(trim(to_varchar(PASSPORT_EXPIRY_DATE)), '')::timestamp_ntz as passportexpirydate,
        to_variant(nullif(trim(to_varchar(PASSPORT_NUMBER)), '')) as passport_number__v,
        nullif(trim(to_varchar(TAN_NUMBER)), '') as tan_number,
        to_variant(nullif(trim(to_varchar(VOTER_ID_NUMBER)), '')) as voter_id_number__v,
        REC_REFRESH_AT as ldts,
        record_source || '_' || IDENTIFICATION_TYPE_CODE as ktag
    from {{ ref('up_mt__uwr_pol_prp_pp_sp_pv__sat_party_identification') }}
),
t7 as (
    select
        parent_bk,
        max(aadhaar_verification_status) as aadhaar_verification_status,
        max(age_proof_type) as age_proof_type,
        max(cin_number) as cin_number,
        max(driving_licence_expiry_date) as driving_licence_expiry_date,
        max(driving_licence_number) as driving_licence_number,
        max(eia_number) as eia_number,
        max(gst_registration_status) as gst_registration_status,
        max(gst_taxpayer_type) as gst_taxpayer_type,
        max(identification_expiry_date) as identification_expiry_date,
        max(identification_issue_date) as identification_issue_date,
        max(identification_issuing_authority) as identification_issuing_authority,
        max(identification_number) as identification_number,
        max(identification_verified_indicator) as identification_verified_indicator,
        max(insurancerepositoryname) as insurancerepositoryname,
        max(nrega_card_number) as nrega_card_number,
        max(ovd_category) as ovd_category,
        max(pan_verification_status) as pan_verification_status,
        max(passportexpirydate) as passportexpirydate,
        max(tan_number) as tan_number,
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
v_aadhaar_number_rows as (
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t0_raw
    where parent_bk is not null and aadhaar_number__v is not null
    union all
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t5_raw
    where parent_bk is not null and aadhaar_number__v is not null
    union all
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t7_raw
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
v_ckycnumber_rows as (
    select parent_bk, ktag, to_variant(ckycnumber__v) as v, ldts from t0_raw
    where parent_bk is not null and ckycnumber__v is not null
    union all
    select parent_bk, ktag, to_variant(ckycnumber__v) as v, ldts from t5_raw
    where parent_bk is not null and ckycnumber__v is not null
    union all
    select parent_bk, ktag, to_variant(ckycnumber__v) as v, ldts from t7_raw
    where parent_bk is not null and ckycnumber__v is not null
),
v_ckycnumber as (
    select parent_bk, object_agg(ktag, v) as ckycnumber
    from (
        select * from v_ckycnumber_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_gstin_rows as (
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t0_raw
    where parent_bk is not null and gstin__v is not null
    union all
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t5_raw
    where parent_bk is not null and gstin__v is not null
    union all
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t7_raw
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
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t0_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t3_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t5_raw
    where parent_bk is not null and pan_number__v is not null
    union all
    select parent_bk, ktag, to_variant(pan_number__v) as v, ldts from t7_raw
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
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t0_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t4_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t5_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t6_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t7_raw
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
    select parent_bk, ktag, to_variant(voter_id_number__v) as v, ldts from t0_raw
    where parent_bk is not null and voter_id_number__v is not null
    union all
    select parent_bk, ktag, to_variant(voter_id_number__v) as v, ldts from t5_raw
    where parent_bk is not null and voter_id_number__v is not null
    union all
    select parent_bk, ktag, to_variant(voter_id_number__v) as v, ldts from t7_raw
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
    coalesce(t0.aadhaar_verification_status, t5.aadhaar_verification_status, t7.aadhaar_verification_status) as aadhaar_verification_status,
    coalesce(t0.age_proof_type, t5.age_proof_type, t7.age_proof_type) as age_proof_type,
    coalesce(t0.cin_number, t5.cin_number, t7.cin_number) as cin_number,
    coalesce(t0.driving_licence_expiry_date, t5.driving_licence_expiry_date, t7.driving_licence_expiry_date) as driving_licence_expiry_date,
    coalesce(t0.driving_licence_number, t5.driving_licence_number, t7.driving_licence_number) as driving_licence_number,
    coalesce(t0.eia_number, t5.eia_number, t7.eia_number) as eia_number,
    coalesce(t0.gst_registration_status, t5.gst_registration_status, t7.gst_registration_status) as gst_registration_status,
    coalesce(t0.gst_taxpayer_type, t5.gst_taxpayer_type, t7.gst_taxpayer_type) as gst_taxpayer_type,
    coalesce(t0.identification_expiry_date, t5.identification_expiry_date, t7.identification_expiry_date) as identification_expiry_date,
    coalesce(t0.identification_issue_date, t4.identification_issue_date, t5.identification_issue_date, t6.identification_issue_date, t7.identification_issue_date) as identification_issue_date,
    coalesce(t0.identification_issuing_authority, t5.identification_issuing_authority, t7.identification_issuing_authority) as identification_issuing_authority,
    coalesce(t0.identification_number, t1.identification_number, t2.identification_number, t5.identification_number, t7.identification_number) as identification_number,
    coalesce(t0.identification_verified_indicator, t5.identification_verified_indicator, t7.identification_verified_indicator) as identification_verified_indicator,
    coalesce(t0.insurancerepositoryname, t5.insurancerepositoryname, t7.insurancerepositoryname) as insurancerepositoryname,
    coalesce(t0.nrega_card_number, t5.nrega_card_number, t7.nrega_card_number) as nrega_card_number,
    coalesce(t0.ovd_category, t5.ovd_category, t7.ovd_category) as ovd_category,
    coalesce(t0.pan_verification_status, t5.pan_verification_status, t7.pan_verification_status) as pan_verification_status,
    coalesce(t0.passportexpirydate, t4.passportexpirydate, t5.passportexpirydate, t6.passportexpirydate, t7.passportexpirydate) as passportexpirydate,
    coalesce(t0.tan_number, t5.tan_number, t7.tan_number) as tan_number,
    v_aadhaar_number.aadhaar_number::variant as aadhaar_number,
    v_ckycnumber.ckycnumber::variant as ckycnumber,
    v_gstin.gstin::variant as gstin,
    v_pan_number.pan_number::variant as pan_number,
    v_passport_number.passport_number::variant as passport_number,
    v_voter_id_number.voter_id_number::variant as voter_id_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW' end,
        case when t1.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PARTY' end,
        case when t2.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_PARTY' end,
        case when t3.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t4.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t5.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t6.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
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
left join v_aadhaar_number on v_aadhaar_number.parent_bk = ak.parent_bk
left join v_ckycnumber on v_ckycnumber.parent_bk = ak.parent_bk
left join v_gstin on v_gstin.parent_bk = ak.parent_bk
left join v_pan_number on v_pan_number.parent_bk = ak.parent_bk
left join v_passport_number on v_passport_number.parent_bk = ak.parent_bk
left join v_voter_id_number on v_voter_id_number.parent_bk = ak.parent_bk
