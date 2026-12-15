{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTIFICATION (Maximus Partner), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (AADHAAR_NUMBER, GSTIN, PAN_NUMBER, PASSPORT_NUMBER, VOTER_ID_NUMBER, CKYCNUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mp__party_identification, the single source_model of sat_party_identification_maxi_prtnr.
with
t0_raw as (
    select
        foreign_key as parent_bk,
        nullif(trim(to_varchar(passport_issue_date)), '') as identification_issue_date,
        nullif(trim(to_varchar((passport_expiry_date)::timestamp_ntz)), '') as passportexpirydate,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_prop_msdp_pv') }}
),
t0 as (
    select parent_bk, identification_issue_date, passportexpirydate, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(identification_issue_date, passportexpirydate) desc) = 1
),
t1_raw as (
    select
        bagic_employee_code as parent_bk,
        to_variant(nullif(trim(to_varchar(aadhaar_number)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(poa_aadhar_card_status)), '') as aadhaar_verification_status,
        nullif(trim(to_varchar(dob_proof)), '') as age_proof_type,
        nullif(trim(to_varchar(cin_number)), '') as cin_number,
        nullif(trim(to_varchar(driving_license_expiry_date)), '') as driving_licence_expiry_date,
        nullif(trim(to_varchar(driving_license_number)), '') as driving_licence_number,
        nullif(trim(to_varchar(eia_number)), '') as eia_number,
        nullif(trim(to_varchar(poi_form_60_status)), '') as form60indicator,
        to_variant(nullif(trim(to_varchar(gstinuin)), '')) as gstin__v,
        nullif(trim(to_varchar(gstn_regn_status)), '') as gst_registration_status,
        nullif(trim(to_varchar(taxpayer_type)), '') as gst_taxpayer_type,
        nullif(trim(to_varchar(coalesce(date_of_expiry, expiry_date, sez_expiry_date))), '') as identification_expiry_date,
        nullif(trim(to_varchar(coalesce(address_proof_effective_date, driving_license_issue_date, gstin_issuance_dt, identification_proof_effective_date, passport_issue_date, sepz_registration_date, sez_registration_date))), '') as identification_issue_date,
        nullif(trim(to_varchar(driving_license_place_of_issue)), '') as identification_issuing_authority,
        nullif(trim(to_varchar(coalesce(aadhaar_enrollment_no, abha_id, existing_partner_id, hospital_id, identifier, id_number, partner_ref, registration_no, sepz_registration_no, sez_registration_no, service_tax_no, rohini_code, vid))), '') as identification_number,
        nullif(trim(to_varchar(coalesce(identification_proof, id_type, id_type1))), '') as identification_type_code,
        nullif(trim(to_varchar(coalesce(claim_poa_status, claim_poi_status, e_insurance_demat_account_verified, poa_driving_license_status, poa_nrega_job_card_status, poa_passport_status))), '') as identification_verified_indicator,
        nullif(trim(to_varchar(insurance_repository_code)), '') as insurancerepositoryname,
        nullif(trim(to_varchar(nrega_job_card)), '') as nrega_card_number,
        nullif(trim(to_varchar(proof_of_address_submitted_for_current_permanent_overseas_address)), '') as ovd_category,
        to_variant(nullif(trim(to_varchar(pan_no)), '')) as pan_number__v,
        nullif(trim(to_varchar(poi_pan_card_status)), '') as pan_verification_status,
        nullif(trim(to_varchar((passport_expiry_date)::timestamp_ntz)), '') as passportexpirydate,
        to_variant(nullif(trim(to_varchar(passport_number)), '')) as passport_number__v,
        nullif(trim(to_varchar(tan_number)), '') as tan_number,
        to_variant(nullif(trim(to_varchar(voter_id)), '')) as voter_id_number__v,
        to_variant(nullif(trim(to_varchar(ckyc_number)), '')) as ckycnumber__v,
        REC_REFRESH_AT as ldts,
        'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t1 as (
    select parent_bk, aadhaar_verification_status, age_proof_type, cin_number, driving_licence_expiry_date, driving_licence_number, eia_number, form60indicator, gst_registration_status, gst_taxpayer_type, identification_expiry_date, identification_issue_date, identification_issuing_authority, identification_number, identification_type_code, identification_verified_indicator, insurancerepositoryname, nrega_card_number, ovd_category, pan_verification_status, passportexpirydate, tan_number, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(aadhaar_verification_status, age_proof_type, cin_number, driving_licence_expiry_date, driving_licence_number, eia_number, form60indicator, gst_registration_status, gst_taxpayer_type, identification_expiry_date, identification_issue_date, identification_issuing_authority, identification_number, identification_type_code, identification_verified_indicator, insurancerepositoryname, nrega_card_number, ovd_category, pan_verification_status, passportexpirydate, tan_number) desc) = 1
),
t2_raw as (
    select
        foreign_key as parent_bk,
        nullif(trim(to_varchar(passport_file_no)), '') as passport_file_number,
        nullif(trim(to_varchar(passport_issue_country)), '') as passport_issuing_country,
        REC_REFRESH_AT as ldts,
        'pd_prop_msdp_pv' as ktag
    from {{ ref('stg_mp__pd_prop_msdp_pv') }}
),
t2 as (
    select parent_bk, passport_file_number, passport_issuing_country, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(passport_file_number, passport_issuing_country) desc) = 1
),
t3_raw as (
    select
        bagic_employee_code as parent_bk,
        nullif(trim(to_varchar(address_proof)), '') as addressprooftype,
        nullif(trim(to_varchar(eia_details)), '') as eiaaccountdetails,
        nullif(trim(to_varchar(eia_available)), '') as eia_available_indicator,
        nullif(trim(to_varchar(eia_credit_required)), '') as eia_credit_required_indicator,
        nullif(trim(to_varchar(eia_when_linked)), '') as eia_linked_date,
        nullif(trim(to_varchar(eia_required)), '') as eia_required_indicator,
        nullif(trim(to_varchar(coalesce(name_as_per_aadhaar, name_as_per_ckyc, name_as_per_pan))), '') as nameasperidentification,
        nullif(trim(to_varchar(proof_of_address_submitted_for_current_permanent_overseas_addressothers)), '') as ovdcategoryotherdetail,
        nullif(trim(to_varchar(passport_file_no)), '') as passport_file_number,
        nullif(trim(to_varchar(passport_issue_country)), '') as passport_issuing_country,
        REC_REFRESH_AT as ldts,
        'pd_prop_sp_pv' as ktag
    from {{ ref('stg_mp__pd_prop_sp_pv') }}
),
t3 as (
    select parent_bk, addressprooftype, eiaaccountdetails, eia_available_indicator, eia_credit_required_indicator, eia_linked_date, eia_required_indicator, nameasperidentification, ovdcategoryotherdetail, passport_file_number, passport_issuing_country, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(addressprooftype, eiaaccountdetails, eia_available_indicator, eia_credit_required_indicator, eia_linked_date, eia_required_indicator, nameasperidentification, ovdcategoryotherdetail, passport_file_number, passport_issuing_country) desc) = 1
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
v_aadhaar_number_rows as (
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t1_raw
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
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t1_raw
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
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t1_raw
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
    select parent_bk, ktag, to_variant(voter_id_number__v) as v, ldts from t1_raw
    where parent_bk is not null and voter_id_number__v is not null
),
v_voter_id_number as (
    select parent_bk, object_agg(ktag, v) as voter_id_number
    from (
        select * from v_voter_id_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_ckycnumber_rows as (
    select parent_bk, ktag, to_variant(ckycnumber__v) as v, ldts from t1_raw
    where parent_bk is not null and ckycnumber__v is not null
),
v_ckycnumber as (
    select parent_bk, object_agg(ktag, v) as ckycnumber
    from (
        select * from v_ckycnumber_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    t1.aadhaar_verification_status as aadhaar_verification_status,
    t1.age_proof_type as age_proof_type,
    t1.cin_number as cin_number,
    t1.driving_licence_expiry_date as driving_licence_expiry_date,
    t1.driving_licence_number as driving_licence_number,
    t1.eia_number as eia_number,
    t1.form60indicator as form60indicator,
    t1.gst_registration_status as gst_registration_status,
    t1.gst_taxpayer_type as gst_taxpayer_type,
    t1.identification_expiry_date as identification_expiry_date,
    coalesce(t0.identification_issue_date, t1.identification_issue_date) as identification_issue_date,
    t1.identification_issuing_authority as identification_issuing_authority,
    t1.identification_number as identification_number,
    t1.identification_type_code as identification_type_code,
    t1.identification_verified_indicator as identification_verified_indicator,
    t1.insurancerepositoryname as insurancerepositoryname,
    t1.nrega_card_number as nrega_card_number,
    t1.ovd_category as ovd_category,
    t1.pan_verification_status as pan_verification_status,
    coalesce(t0.passportexpirydate, t1.passportexpirydate) as passportexpirydate,
    t1.tan_number as tan_number,
    t3.addressprooftype as addressprooftype,
    t3.eiaaccountdetails as eiaaccountdetails,
    t3.eia_available_indicator as eia_available_indicator,
    t3.eia_credit_required_indicator as eia_credit_required_indicator,
    t3.eia_linked_date as eia_linked_date,
    t3.eia_required_indicator as eia_required_indicator,
    t3.nameasperidentification as nameasperidentification,
    t3.ovdcategoryotherdetail as ovdcategoryotherdetail,
    coalesce(t2.passport_file_number, t3.passport_file_number) as passport_file_number,
    coalesce(t2.passport_issuing_country, t3.passport_issuing_country) as passport_issuing_country,
    v_aadhaar_number.aadhaar_number::variant as aadhaar_number,
    v_gstin.gstin::variant as gstin,
    v_pan_number.pan_number::variant as pan_number,
    v_passport_number.passport_number::variant as passport_number,
    v_voter_id_number.voter_id_number::variant as voter_id_number,
    v_ckycnumber.ckycnumber::variant as ckycnumber,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t1.parent_bk is not null then 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t2.parent_bk is not null then 'pd_prop_msdp_pv' end,
        case when t3.parent_bk is not null then 'pd_prop_sp_pv' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join v_aadhaar_number on v_aadhaar_number.parent_bk = ak.parent_bk
left join v_gstin on v_gstin.parent_bk = ak.parent_bk
left join v_pan_number on v_pan_number.parent_bk = ak.parent_bk
left join v_passport_number on v_passport_number.parent_bk = ak.parent_bk
left join v_voter_id_number on v_voter_id_number.parent_bk = ak.parent_bk
left join v_ckycnumber on v_ckycnumber.parent_bk = ak.parent_bk
