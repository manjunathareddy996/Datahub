{{ config(materialized='view') }}

-- Layer-1 cast for Maximus Travel source view
--   NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW
--
-- This view CARRIES MAP ROWS; it is a start view for the key and payload layers.
--
-- Typing: flattened JSON shreds and pivoted EAV views with no source type list, so every
-- value is cast to a trimmed VARCHAR. An absent EAV label on this feed is the EMPTY
-- STRING, not NULL, which is why each value is nullif(trim(...),'') here and why every
-- key is guarded again in mt_keyrules.render_key().
--
-- Every source identifier is DOUBLE-QUOTED (directive D-QUOTE): seven column names in
-- this feed begin with a digit and do not compile unquoted. Their aliases carry a col_
-- prefix for the same reason -- an alias may not begin with a digit either.
--
-- Shred lineage carried through deliberately (FOREIGN_KEY, KEY_HASH, PARENT_KEY_HASH, PARENT_RECORD_HASH): it appears in no row of the map and
-- the whole sub-document key layer is built on it.

with source as (

    select
    "FOREIGN_KEY" as foreign_key,
    "PARENT_RECORD_HASH" as parent_record_hash,
    "PARENT_KEY_HASH" as parent_key_hash,
    "KEY_HASH" as key_hash,
    try_to_timestamp_ntz(trim(to_varchar("INC_JOB_CREATED_AT"))) as inc_job_created_at,
    nullif(trim(to_varchar("REC_REFRESH_AT")), '') as rec_refresh_at,
    cast(null as varchar) as col_64_vb_status, -- DROPPED FROM SOURCE (64_VB_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as acceptance_of_risk_priority, -- DROPPED FROM SOURCE (ACCEPTANCE_OF_RISK_PRIORITY): still referenced downstream, see impact report
    cast(null as varchar) as acceptance_to_analytical_description, -- DROPPED FROM SOURCE (ACCEPTANCE_TO_ANALYTICAL_DESCRIPTION): still referenced downstream, see impact report
    cast(null as varchar) as account_type, -- DROPPED FROM SOURCE (ACCOUNT_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as action, -- DROPPED FROM SOURCE (ACTION): still referenced downstream, see impact report
    cast(null as varchar) as address_for_reference, -- DROPPED FROM SOURCE (ADDRESS_FOR_REFERENCE): still referenced downstream, see impact report
    cast(null as varchar) as add_on_covers, -- DROPPED FROM SOURCE (ADD_ON_COVERS): still referenced downstream, see impact report
    cast(null as varchar) as alertdate, -- DROPPED FROM SOURCE (ALERTDATE): still referenced downstream, see impact report
    cast(null as varchar) as alternate_mobile_numberclaims, -- DROPPED FROM SOURCE (ALTERNATE_MOBILE_NUMBERCLAIMS): still referenced downstream, see impact report
    cast(null as varchar) as alternate_mobile_number_belongs_to, -- DROPPED FROM SOURCE (ALTERNATE_MOBILE_NUMBER_BELONGS_TO): still referenced downstream, see impact report
    cast(null as varchar) as analytical_trigger_feedback, -- DROPPED FROM SOURCE (ANALYTICAL_TRIGGER_FEEDBACK): still referenced downstream, see impact report
    nullif(trim(to_varchar("ANY_SPECIAL_REMARKS")), '') as any_special_remarks,
    nullif(trim(to_varchar("AREA")), '') as area,
    cast(null as varchar) as areaclaim, -- DROPPED FROM SOURCE (AREACLAIM): still referenced downstream, see impact report
    cast(null as varchar) as are_you_claiming_for_add_on, -- DROPPED FROM SOURCE (ARE_YOU_CLAIMING_FOR_ADD_ON): still referenced downstream, see impact report
    nullif(trim(to_varchar("BANK_ACCOUNT_NUMBER")), '') as bank_account_number,
    nullif(trim(to_varchar("BANK_ACCOUNT_TYPE")), '') as bank_account_type,
    cast(null as varchar) as bank_branch, -- DROPPED FROM SOURCE (BANK_BRANCH): still referenced downstream, see impact report
    nullif(trim(to_varchar("BANK_IFSC_CODE")), '') as bank_ifsc_code,
    cast(null as varchar) as bank_name, -- DROPPED FROM SOURCE (BANK_NAME): still referenced downstream, see impact report
    cast(null as varchar) as break_in, -- DROPPED FROM SOURCE (BREAK_IN): still referenced downstream, see impact report
    cast(null as varchar) as bucket_description, -- DROPPED FROM SOURCE (BUCKET_DESCRIPTION): still referenced downstream, see impact report
    cast(null as varchar) as business_type, -- DROPPED FROM SOURCE (BUSINESS_TYPE): still referenced downstream, see impact report
    nullif(trim(to_varchar("CALLER_EMAIL_ID")), '') as caller_email_id,
    cast(null as varchar) as case_filed_before, -- DROPPED FROM SOURCE (CASE_FILED_BEFORE): still referenced downstream, see impact report
    cast(null as varchar) as catastrophic_event_code, -- DROPPED FROM SOURCE (CATASTROPHIC_EVENT_CODE): still referenced downstream, see impact report
    nullif(trim(to_varchar("CAUSE_OF_CLAIM")), '') as cause_of_claim,
    cast(null as varchar) as cause_of_loss, -- DROPPED FROM SOURCE (CAUSE_OF_LOSS): still referenced downstream, see impact report
    cast(null as varchar) as channel_name, -- DROPPED FROM SOURCE (CHANNEL_NAME): still referenced downstream, see impact report
    nullif(trim(to_varchar("CITY")), '') as city,
    cast(null as varchar) as claimno, -- DROPPED FROM SOURCE (CLAIMNO): still referenced downstream, see impact report
    nullif(trim(to_varchar("CLAIM_CIRCUMSTANCES")), '') as claim_circumstances,
    nullif(trim(to_varchar("CLAIM_CLOSE_REASON")), '') as claim_close_reason,
    nullif(trim(to_varchar("CLAIM_CLOSE_REMARKS")), '') as claim_close_remarks,
    cast(null as varchar) as claim_court_party_code, -- DROPPED FROM SOURCE (CLAIM_COURT_PARTY_CODE): still referenced downstream, see impact report
    cast(null as varchar) as claim_handling_location_codemact_location_code, -- DROPPED FROM SOURCE (CLAIM_HANDLING_LOCATION_CODEMACT_LOCATION_CODE): still referenced downstream, see impact report
    cast(null as varchar) as claim_intimation_time, -- DROPPED FROM SOURCE (CLAIM_INTIMATION_TIME): still referenced downstream, see impact report
    cast(null as varchar) as claim_intimation_type, -- DROPPED FROM SOURCE (CLAIM_INTIMATION_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as claim_intimator_mobile_number, -- DROPPED FROM SOURCE (CLAIM_INTIMATOR_MOBILE_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as claim_intimator_name, -- DROPPED FROM SOURCE (CLAIM_INTIMATOR_NAME): still referenced downstream, see impact report
    cast(null as varchar) as claim_location, -- DROPPED FROM SOURCE (CLAIM_LOCATION): still referenced downstream, see impact report
    nullif(trim(to_varchar("CLAIM_OWNER")), '') as claim_owner,
    cast(null as varchar) as claim_registration_date, -- DROPPED FROM SOURCE (CLAIM_REGISTRATION_DATE): still referenced downstream, see impact report
    cast(null as varchar) as claim_registration_location_, -- DROPPED FROM SOURCE (CLAIM_REGISTRATION_LOCATION_): still referenced downstream, see impact report
    cast(null as varchar) as claim_registration_time, -- DROPPED FROM SOURCE (CLAIM_REGISTRATION_TIME): still referenced downstream, see impact report
    nullif(trim(to_varchar("CLAIM_REOPENING_TYPE")), '') as claim_reopening_type,
    nullif(trim(to_varchar("CLAIM_REPORTED_BY")), '') as claim_reported_by,
    cast(null as varchar) as claim_requirement_status, -- DROPPED FROM SOURCE (CLAIM_REQUIREMENT_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as claim_status_remark, -- DROPPED FROM SOURCE (CLAIM_STATUS_REMARK): still referenced downstream, see impact report
    nullif(trim(to_varchar("CLAIM_SUBSTATUS")), '') as claim_substatus,
    nullif(trim(to_varchar("CLAIM_TYPES")), '') as claim_types,
    nullif(trim(to_varchar("CLONE_TYPE")), '') as clone_type,
    cast(null as varchar) as coinsurance_applicability, -- DROPPED FROM SOURCE (COINSURANCE_APPLICABILITY): still referenced downstream, see impact report
    nullif(trim(to_varchar("COINSURANCE_APPLICABLE")), '') as coinsurance_applicable,
    cast(null as varchar) as coinsurance_contribution, -- DROPPED FROM SOURCE (COINSURANCE_CONTRIBUTION): still referenced downstream, see impact report
    cast(null as varchar) as coinsurance_type, -- DROPPED FROM SOURCE (COINSURANCE_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as coi_status, -- DROPPED FROM SOURCE (COI_STATUS): still referenced downstream, see impact report
    nullif(trim(to_varchar("COMMENTS")), '') as comments,
    nullif(trim(to_varchar("COMMUNICATION_CONTACT_NUMBER")), '') as communication_contact_number,
    nullif(trim(to_varchar("COMMUNICATION_EMAIL_ID")), '') as communication_email_id,
    cast(null as varchar) as correspondence_address, -- DROPPED FROM SOURCE (CORRESPONDENCE_ADDRESS): still referenced downstream, see impact report
    nullif(trim(to_varchar("COUNTRY_OF_LOSS")), '') as country_of_loss,
    nullif(trim(to_varchar("COURIER_NAME")), '') as courier_name,
    cast(null as varchar) as court_location_as_per_intimation_details, -- DROPPED FROM SOURCE (COURT_LOCATION_AS_PER_INTIMATION_DETAILS): still referenced downstream, see impact report
    cast(null as varchar) as court_name_as_per_intimation_details, -- DROPPED FROM SOURCE (COURT_NAME_AS_PER_INTIMATION_DETAILS): still referenced downstream, see impact report
    cast(null as varchar) as court_type, -- DROPPED FROM SOURCE (COURT_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as cover_name, -- DROPPED FROM SOURCE (COVER_NAME): still referenced downstream, see impact report
    cast(null as varchar) as creditscore, -- DROPPED FROM SOURCE (CREDITSCORE): still referenced downstream, see impact report
    cast(null as varchar) as cross_sell_policies_purchased, -- DROPPED FROM SOURCE (CROSS_SELL_POLICIES_PURCHASED): still referenced downstream, see impact report
    cast(null as varchar) as customerid, -- DROPPED FROM SOURCE (CUSTOMERID): still referenced downstream, see impact report
    cast(null as varchar) as customer_active_period_with_bagic_in_year, -- DROPPED FROM SOURCE (CUSTOMER_ACTIVE_PERIOD_WITH_BAGIC_IN_YEAR): still referenced downstream, see impact report
    cast(null as varchar) as customer_age_slab, -- DROPPED FROM SOURCE (CUSTOMER_AGE_SLAB): still referenced downstream, see impact report
    cast(null as varchar) as customer_digital_claim_form_consent_received, -- DROPPED FROM SOURCE (CUSTOMER_DIGITAL_CLAIM_FORM_CONSENT_RECEIVED): still referenced downstream, see impact report
    cast(null as varchar) as customer_income_segment, -- DROPPED FROM SOURCE (CUSTOMER_INCOME_SEGMENT): still referenced downstream, see impact report
    cast(null as varchar) as customer_location_by_district, -- DROPPED FROM SOURCE (CUSTOMER_LOCATION_BY_DISTRICT): still referenced downstream, see impact report
    cast(null as varchar) as customer_location_by_state, -- DROPPED FROM SOURCE (CUSTOMER_LOCATION_BY_STATE): still referenced downstream, see impact report
    cast(null as varchar) as customer_location_by_tehsil, -- DROPPED FROM SOURCE (CUSTOMER_LOCATION_BY_TEHSIL): still referenced downstream, see impact report
    cast(null as varchar) as customer_taking_policies_from_multiple_channels, -- DROPPED FROM SOURCE (CUSTOMER_TAKING_POLICIES_FROM_MULTIPLE_CHANNELS): still referenced downstream, see impact report
    cast(null as varchar) as customer_type_retail_or_institutional, -- DROPPED FROM SOURCE (CUSTOMER_TYPE_RETAIL_OR_INSTITUTIONAL): still referenced downstream, see impact report
    cast(null as varchar) as date_of_accident, -- DROPPED FROM SOURCE (DATE_OF_ACCIDENT): still referenced downstream, see impact report
    cast(null as varchar) as date_of_death, -- DROPPED FROM SOURCE (DATE_OF_DEATH): still referenced downstream, see impact report
    cast(null as varchar) as dealer_code, -- DROPPED FROM SOURCE (DEALER_CODE): still referenced downstream, see impact report
    nullif(trim(to_varchar("DEDUCTIBLE_COMMENT")), '') as deductible_comment,
    cast(null as varchar) as delay_reason_for_registration, -- DROPPED FROM SOURCE (DELAY_REASON_FOR_REGISTRATION): still referenced downstream, see impact report
    cast(null as varchar) as description_of_loss, -- DROPPED FROM SOURCE (DESCRIPTION_OF_LOSS): still referenced downstream, see impact report
    nullif(trim(to_varchar("DISEASE_CATEGORY")), '') as disease_category,
    nullif(trim(to_varchar("DOCUMENT_DETAILS")), '') as document_details,
    try_to_timestamp_ntz(nullif(trim(to_varchar("DOCUMENT_RECEIVED_DATE")), ''))::date as document_received_date,
    nullif(trim(to_varchar("DOCUMENT_TYPE_INWARD")), '') as document_type_inward,
    cast(null as varchar) as do_you_want_third_party_involvemnt, -- DROPPED FROM SOURCE (DO_YOU_WANT_THIRD_PARTY_INVOLVEMNT): still referenced downstream, see impact report
    cast(null as varchar) as do_you_want_to_retain_salvage, -- DROPPED FROM SOURCE (DO_YOU_WANT_TO_RETAIN_SALVAGE): still referenced downstream, see impact report
    nullif(trim(to_varchar("EMAIL")), '') as email,
    cast(null as varchar) as enter_ckyc_no, -- DROPPED FROM SOURCE (ENTER_CKYC_NO): still referenced downstream, see impact report
    cast(null as varchar) as enter_dob, -- DROPPED FROM SOURCE (ENTER_DOB): still referenced downstream, see impact report
    cast(null as varchar) as enter_voter_id, -- DROPPED FROM SOURCE (ENTER_VOTER_ID): still referenced downstream, see impact report
    nullif(trim(to_varchar("ESTIMATED_LOSS_AMOUNT")), '') as estimated_loss_amount,
    nullif(trim(to_varchar("EXCLUSION_CODE")), '') as exclusion_code,
    nullif(trim(to_varchar("EXCLUSION_DETAILCONDITION")), '') as exclusion_detailcondition,
    nullif(trim(to_varchar("EXCLUSION_DETAILETRAVEL")), '') as exclusion_detailetravel,
    nullif(trim(to_varchar("EXCLUSION_DETAILGROUP_BUSINESS_TRAVELER_INSURANCE")), '') as exclusion_detailgroup_business_traveler_insurance,
    nullif(trim(to_varchar("EXCLUSION_DETAILSTANDARD_TRAVEL_POLICY")), '') as exclusion_detailstandard_travel_policy,
    nullif(trim(to_varchar("EXCLUSION_DETAILSTANDARD_TRAVEL_POLICY_EXCLUSIONS")), '') as exclusion_detailstandard_travel_policy_exclusions,
    nullif(trim(to_varchar("EXCLUSION_DETAILSTANDARD_TRAVEL_PRIME_EXCLUSIONS")), '') as exclusion_detailstandard_travel_prime_exclusions,
    cast(null as varchar) as execution_required, -- DROPPED FROM SOURCE (EXECUTION_REQUIRED): still referenced downstream, see impact report
    nullif(trim(to_varchar("FINAL_DIAGNOSIS")), '') as final_diagnosis,
    cast(null as varchar) as fir_gd_number, -- DROPPED FROM SOURCE (FIR_GD_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as flag_for_audit, -- DROPPED FROM SOURCE (FLAG_FOR_AUDIT): still referenced downstream, see impact report
    nullif(trim(to_varchar("GENERAL_TEAM_COMMENTS_TRACKING_COMMENTS")), '') as general_team_comments_tracking_comments,
    nullif(trim(to_varchar("GSTN_NUMBER")), '') as gstn_number,
    nullif(trim(to_varchar("HOSPITAL_EMAIL_ID")), '') as hospital_email_id,
    cast(null as varchar) as ho_id, -- DROPPED FROM SOURCE (HO_ID): still referenced downstream, see impact report
    cast(null as varchar) as hub_location, -- DROPPED FROM SOURCE (HUB_LOCATION): still referenced downstream, see impact report
    nullif(trim(to_varchar("ICD_DESCRIPTION")), '') as icd_description,
    nullif(trim(to_varchar("IDENTIFICATION_NUMBER")), '') as identification_number,
    cast(null as varchar) as ifsc, -- DROPPED FROM SOURCE (IFSC): still referenced downstream, see impact report
    cast(null as varchar) as ilm_trigger_selected, -- DROPPED FROM SOURCE (ILM_TRIGGER_SELECTED): still referenced downstream, see impact report
    cast(null as varchar) as insured_aadhar_number, -- DROPPED FROM SOURCE (INSURED_AADHAR_NUMBER): still referenced downstream, see impact report
    nullif(trim(to_varchar("INSURED_CONTACT_NUMBER")), '') as insured_contact_number,
    nullif(trim(to_varchar("INSURED_EMAIL_ID")), '') as insured_email_id,
    cast(null as varchar) as insured_mobile_number, -- DROPPED FROM SOURCE (INSURED_MOBILE_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as insured_name, -- DROPPED FROM SOURCE (INSURED_NAME): still referenced downstream, see impact report
    cast(null as varchar) as insured_pan_number, -- DROPPED FROM SOURCE (INSURED_PAN_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as intermediary_code, -- DROPPED FROM SOURCE (INTERMEDIARY_CODE): still referenced downstream, see impact report
    cast(null as varchar) as intermediary_name, -- DROPPED FROM SOURCE (INTERMEDIARY_NAME): still referenced downstream, see impact report
    nullif(trim(to_varchar("INTERNAL_CLAIM_COMMENTS")), '') as internal_claim_comments,
    nullif(trim(to_varchar("INTIMATION_NUMBER")), '') as intimation_number,
    cast(null as varchar) as investigationflag, -- DROPPED FROM SOURCE (INVESTIGATIONFLAG): still referenced downstream, see impact report
    nullif(trim(to_varchar("INVESTIGATION_ID")), '') as investigation_id,
    nullif(trim(to_varchar("INVESTIGATION_STATUS")), '') as investigation_status,
    try_to_timestamp_ntz(nullif(trim(to_varchar("INWARD_DATE")), ''))::date as inward_date,
    nullif(trim(to_varchar("INWARD_NUMBER")), '') as inward_number,
    nullif(trim(to_varchar("INWARD_PROPERTY_ID")), '') as inward_property_id,
    cast(null as varchar) as isvalid, -- DROPPED FROM SOURCE (ISVALID): still referenced downstream, see impact report
    cast(null as varchar) as is_the_correspondence_address_is_same_as_mentioned_on_policy, -- DROPPED FROM SOURCE (IS_THE_CORRESPONDENCE_ADDRESS_IS_SAME_AS_MENTIONED_ON_POLICY): still referenced downstream, see impact report
    nullif(trim(to_varchar("KEY_CONTACT_NUMBER")), '') as key_contact_number,
    nullif(trim(to_varchar("KEY_EMAIL_ID")), '') as key_email_id,
    nullif(trim(to_varchar("LANDMARK")), '') as landmark,
    cast(null as varchar) as latest_policy_line_of_business, -- DROPPED FROM SOURCE (LATEST_POLICY_LINE_OF_BUSINESS): still referenced downstream, see impact report
    cast(null as varchar) as latest_policy_location_name_of_policy_issuance, -- DROPPED FROM SOURCE (LATEST_POLICY_LOCATION_NAME_OF_POLICY_ISSUANCE): still referenced downstream, see impact report
    cast(null as varchar) as latest_policy_product_name, -- DROPPED FROM SOURCE (LATEST_POLICY_PRODUCT_NAME): still referenced downstream, see impact report
    cast(null as varchar) as latest_policy_sub_channnel, -- DROPPED FROM SOURCE (LATEST_POLICY_SUB_CHANNNEL): still referenced downstream, see impact report
    cast(null as varchar) as latitude, -- DROPPED FROM SOURCE (LATITUDE): still referenced downstream, see impact report
    nullif(trim(to_varchar("LEADERFOLLOWER")), '') as leaderfollower,
    nullif(trim(to_varchar("LINKED_CLAIM_NUMBER")), '') as linked_claim_number,
    cast(null as varchar) as live_video_survey_flag, -- DROPPED FROM SOURCE (LIVE_VIDEO_SURVEY_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as longitude, -- DROPPED FROM SOURCE (LONGITUDE): still referenced downstream, see impact report
    nullif(trim(to_varchar("LOSS_ADDRESS")), '') as loss_address,
    nullif(trim(to_varchar("LOSS_DESCRIPTION")), '') as loss_description,
    cast(null as varchar) as loyality_bucket_by_nomenclature, -- DROPPED FROM SOURCE (LOYALITY_BUCKET_BY_NOMENCLATURE): still referenced downstream, see impact report
    cast(null as varchar) as loyality_bucket_by_severity, -- DROPPED FROM SOURCE (LOYALITY_BUCKET_BY_SEVERITY): still referenced downstream, see impact report
    cast(null as varchar) as loyaltyseverityfinal, -- DROPPED FROM SOURCE (LOYALTYSEVERITYFINAL): still referenced downstream, see impact report
    nullif(trim(to_varchar("MASTER_POLICY_NUMBER")), '') as master_policy_number,
    nullif(trim(to_varchar("MEDICALLY_ADMISSIBLE")), '') as medically_admissible,
    nullif(trim(to_varchar("MEDICAL_CLAIM_NO")), '') as medical_claim_no,
    nullif(trim(to_varchar("MEDICAL_COMMENTS")), '') as medical_comments,
    nullif(trim(to_varchar("MEMBER_NAME")), '') as member_name,
    nullif(trim(to_varchar("MEMBER_UHC_CODE")), '') as member_uhc_code,
    cast(null as varchar) as micr_code, -- DROPPED FROM SOURCE (MICR_CODE): still referenced downstream, see impact report
    nullif(trim(to_varchar("MOBILE_NUMBER")), '') as mobile_number,
    nullif(trim(to_varchar("MODE_OF_DOCUMENT_INWARD")), '') as mode_of_document_inward,
    nullif(trim(to_varchar("MODE_OF_INWARD")), '') as mode_of_inward,
    cast(null as varchar) as name_as_per_pan, -- DROPPED FROM SOURCE (NAME_AS_PER_PAN): still referenced downstream, see impact report
    nullif(trim(to_varchar("NAME_OF_PERSON")), '') as name_of_person,
    cast(null as varchar) as name_of_police_station, -- DROPPED FROM SOURCE (NAME_OF_POLICE_STATION): still referenced downstream, see impact report
    cast(null as varchar) as name_on_bank_ac, -- DROPPED FROM SOURCE (NAME_ON_BANK_AC): still referenced downstream, see impact report
    nullif(trim(to_varchar("NON_DISCLOSURE")), '') as non_disclosure,
    cast(null as varchar) as notified_by, -- DROPPED FROM SOURCE (NOTIFIED_BY): still referenced downstream, see impact report
    cast(null as varchar) as no_of_active_policies, -- DROPPED FROM SOURCE (NO_OF_ACTIVE_POLICIES): still referenced downstream, see impact report
    cast(null as varchar) as other_remarks, -- DROPPED FROM SOURCE (OTHER_REMARKS): still referenced downstream, see impact report
    cast(null as varchar) as ots_flag, -- DROPPED FROM SOURCE (OTS_FLAG): still referenced downstream, see impact report
    nullif(trim(to_varchar("PAN_NUMBER")), '') as pan_number,
    nullif(trim(to_varchar("PASSPORT_NUMBER")), '') as passport_number,
    cast(null as varchar) as pa_cover_expiry_date, -- DROPPED FROM SOURCE (PA_COVER_EXPIRY_DATE): still referenced downstream, see impact report
    cast(null as varchar) as pa_cover_inception_date, -- DROPPED FROM SOURCE (PA_COVER_INCEPTION_DATE): still referenced downstream, see impact report
    nullif(trim(to_varchar("PCS_DESCREPTION")), '') as pcs_descreption,
    cast(null as varchar) as personal_accident_claim_for, -- DROPPED FROM SOURCE (PERSONAL_ACCIDENT_CLAIM_FOR): still referenced downstream, see impact report
    nullif(trim(to_varchar("PINCODE_WHERE_LOSS_HAPPENED")), '') as pincode_where_loss_happened,
    nullif(trim(to_varchar("PIN_CODE")), '') as pin_code,
    nullif(trim(to_varchar("POD_NUMBER")), '') as pod_number,
    nullif(trim(to_varchar("POLICE_REPORTED_DATE")), '') as police_reported_date,
    cast(null as varchar) as police_report_date, -- DROPPED FROM SOURCE (POLICE_REPORT_DATE): still referenced downstream, see impact report
    cast(null as varchar) as police_report_time, -- DROPPED FROM SOURCE (POLICE_REPORT_TIME): still referenced downstream, see impact report
    nullif(trim(to_varchar("POLICY_BRANCH")), '') as policy_branch,
    cast(null as varchar) as policy_expiry_date, -- DROPPED FROM SOURCE (POLICY_EXPIRY_DATE): still referenced downstream, see impact report
    cast(null as varchar) as policy_inception_date, -- DROPPED FROM SOURCE (POLICY_INCEPTION_DATE): still referenced downstream, see impact report
    nullif(trim(to_varchar("POLICY_RISK_COVER_LIST")), '') as policy_risk_cover_list,
    cast(null as varchar) as policy_status, -- DROPPED FROM SOURCE (POLICY_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as portal_flag, -- DROPPED FROM SOURCE (PORTAL_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as priority, -- DROPPED FROM SOURCE (PRIORITY): still referenced downstream, see impact report
    cast(null as varchar) as priority_service, -- DROPPED FROM SOURCE (PRIORITY_SERVICE): still referenced downstream, see impact report
    cast(null as varchar) as productplan, -- DROPPED FROM SOURCE (PRODUCTPLAN): still referenced downstream, see impact report
    cast(null as varchar) as ptpartnerid, -- DROPPED FROM SOURCE (PTPARTNERID): still referenced downstream, see impact report
    cast(null as varchar) as reasonop, -- DROPPED FROM SOURCE (REASONOP): still referenced downstream, see impact report
    cast(null as varchar) as reasontrigger, -- DROPPED FROM SOURCE (REASONTRIGGER): still referenced downstream, see impact report
    cast(null as varchar) as reason_for_ilm_flagging, -- DROPPED FROM SOURCE (REASON_FOR_ILM_FLAGGING): still referenced downstream, see impact report
    nullif(trim(to_varchar("REGISTERED_MOBILE_NUMBER")), '') as registered_mobile_number,
    cast(null as varchar) as registration_flags, -- DROPPED FROM SOURCE (REGISTRATION_FLAGS): still referenced downstream, see impact report
    nullif(trim(to_varchar("REMARKS")), '') as remarks,
    cast(null as varchar) as renewal_date, -- DROPPED FROM SOURCE (RENEWAL_DATE): still referenced downstream, see impact report
    nullif(trim(to_varchar("REPUDIATION_REASON")), '') as repudiation_reason,
    nullif(trim(to_varchar("REPUDIATION_REMARKS")), '') as repudiation_remarks,
    cast(null as varchar) as required_road_side_assistance, -- DROPPED FROM SOURCE (REQUIRED_ROAD_SIDE_ASSISTANCE): still referenced downstream, see impact report
    cast(null as varchar) as retail_customer_profitability_flag_as_per_logic_by_actuary_team, -- DROPPED FROM SOURCE (RETAIL_CUSTOMER_PROFITABILITY_FLAG_AS_PER_LOGIC_BY_ACTUARY_TEAM): still referenced downstream, see impact report
    nullif(trim(to_varchar("RISK_CODE")), '') as risk_code,
    nullif(trim(to_varchar("RISK_DESCRIPTION")), '') as risk_description,
    cast(null as varchar) as risk_priority_feedback, -- DROPPED FROM SOURCE (RISK_PRIORITY_FEEDBACK): still referenced downstream, see impact report
    nullif(trim(to_varchar("RISK_SERIAL_NO")), '') as risk_serial_no,
    cast(null as varchar) as route_claim_through_advisory_committee, -- DROPPED FROM SOURCE (ROUTE_CLAIM_THROUGH_ADVISORY_COMMITTEE): still referenced downstream, see impact report
    cast(null as varchar) as score, -- DROPPED FROM SOURCE (SCORE): still referenced downstream, see impact report
    cast(null as varchar) as scrutiny_status, -- DROPPED FROM SOURCE (SCRUTINY_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as select_inspection_address, -- DROPPED FROM SOURCE (SELECT_INSPECTION_ADDRESS): still referenced downstream, see impact report
    nullif(trim(to_varchar("SENDER_NAME")), '') as sender_name,
    nullif(trim(to_varchar("SOURCE_OF_INTIMATION")), '') as source_of_intimation,
    nullif(trim(to_varchar("SPECIAL_ENCLOSURES_DETAILS")), '') as special_enclosures_details,
    nullif(trim(to_varchar("SPECIAL_ENCLOSURES_FLAG")), '') as special_enclosures_flag,
    cast(null as varchar) as spot_survey, -- DROPPED FROM SOURCE (SPOT_SURVEY): still referenced downstream, see impact report
    nullif(trim(to_varchar("STATE")), '') as state,
    cast(null as varchar) as stateclaim, -- DROPPED FROM SOURCE (STATECLAIM): still referenced downstream, see impact report
    nullif(trim(to_varchar("STORED_COMPANY_CODE")), '') as stored_company_code,
    nullif(trim(to_varchar("STORED_COUNTRY_CODE")), '') as stored_country_code,
    nullif(trim(to_varchar("STORED_LOB_CODE")), '') as stored_lob_code,
    nullif(trim(to_varchar("STORED_PRODUCT_CODE")), '') as stored_product_code,
    nullif(trim(to_varchar("STORED_STATE_CODE")), '') as stored_state_code,
    cast(null as varchar) as street, -- DROPPED FROM SOURCE (STREET): still referenced downstream, see impact report
    cast(null as varchar) as subchannel_name, -- DROPPED FROM SOURCE (SUBCHANNEL_NAME): still referenced downstream, see impact report
    cast(null as varchar) as sub_imd_code, -- DROPPED FROM SOURCE (SUB_IMD_CODE): still referenced downstream, see impact report
    cast(null as varchar) as sub_imd_name, -- DROPPED FROM SOURCE (SUB_IMD_NAME): still referenced downstream, see impact report
    cast(null as varchar) as survey_flag, -- DROPPED FROM SOURCE (SURVEY_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as survey_report_status, -- DROPPED FROM SOURCE (SURVEY_REPORT_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as tat_exceeded_for_delay_in_registration, -- DROPPED FROM SOURCE (TAT_EXCEEDED_FOR_DELAY_IN_REGISTRATION): still referenced downstream, see impact report
    nullif(trim(to_varchar("TELEPHONE_NUMBER")), '') as telephone_number,
    cast(null as varchar) as time_of_accident, -- DROPPED FROM SOURCE (TIME_OF_ACCIDENT): still referenced downstream, see impact report
    cast(null as varchar) as total_incurred_amount_for_claims_raised_by_customers, -- DROPPED FROM SOURCE (TOTAL_INCURRED_AMOUNT_FOR_CLAIMS_RAISED_BY_CUSTOMERS): still referenced downstream, see impact report
    cast(null as varchar) as total_policies_purchased, -- DROPPED FROM SOURCE (TOTAL_POLICIES_PURCHASED): still referenced downstream, see impact report
    cast(null as varchar) as total_premium_paid, -- DROPPED FROM SOURCE (TOTAL_PREMIUM_PAID): still referenced downstream, see impact report
    cast(null as varchar) as tp_involvement_, -- DROPPED FROM SOURCE (TP_INVOLVEMENT_): still referenced downstream, see impact report
    nullif(trim(to_varchar("TYPE_OF_CLAIM")), '') as type_of_claim,
    cast(null as varchar) as unique_customer_id, -- DROPPED FROM SOURCE (UNIQUE_CUSTOMER_ID): still referenced downstream, see impact report
    nullif(trim(to_varchar("EXCLUSION_DETAILBHARAT_BHRAMAN")), '') as exclusion_detailbharat_bhraman -- NEW IN SOURCE
    from {{ source('maximus_travel_raw', 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW') }}

)

select * from source
