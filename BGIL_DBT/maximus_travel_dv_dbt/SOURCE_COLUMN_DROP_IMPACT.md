# Maximus Travel: source column drop impact

Source views changed (columns dropped/added). stg_ models rewritten to match. Dropped columns that no downstream model references were removed. Dropped columns that downstream models still reference are kept in the stg as `cast(null as varchar)` placeholders so the project still compiles; the list below shows who uses them.


## stg_mt__clm_clmd_clma_msp_msd_prop_pv
- dropped: 19 (removed outright: 0, kept as NULL placeholder because still used: 19)
- added: none


Still used downstream (model -> dropped columns):

- `stg2_mt__clm_clmd_clma_msp_msd_prop_pv`: COVER_TAKEN, FRAUD_TRIGGER_TYPE, FRAUD_TYPE
- `stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_approval_action`: APPROVER, APPROVEREJECT, APPROVER_REMARKS, REQUESTED_BY, REQUESTOR_REMARKS
- `stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_benefit_head`: COVER_TAKEN
- `stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_fraud`: FRAUD_APPROVER, FRAUD_APPROVER_REMARKS, FRAUD_CLASSIFICATION, FRAUD_REQUESTED_BY, SEVERITY_OF_FRAUD
- `stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_litigation`: DEFENSE_CLASSIFICATION, DEFENSE_STATUS, DEFENSE_TRIGGER_TYPE, DEFENSE_TYPE, SEVERITY_OF_DEFENSE
- `up_mt__clm_clmd_clma_msp_msd_prop_pv__aug_sat_aug_document_requirement_reminder`: 3RD_REMINDER_DATE

## stg_mt__clm_clmd_clmap_pv
- dropped: 199 (removed outright: 59, kept as NULL placeholder because still used: 140)
- added: EXCLUSION_DETAILBHARAT_BHRAMAN

- removed, no downstream use: ACCOUNT_NUMBER, CAMCOM_IMAGE_UPLOAD_STATUS, CHASSIS_NUMBER, CURRENT_NCB, CURRENT_NCB_RATE, DO_YOU_WANT_TO_CLAIM_FOR_OWNER_DRIVER_, DRIVER_AGE, DRIVER_DATE_OF_BIRTH, DRIVER_LICENSE_NUMBER, DRIVER_LICENSE_PLACE_OF_ISSUE, DRIVER_LICENSE_TYPE, DRIVER_NAME, DRIVER_RELATION_WITH_INSURED, ENGINE_NUMBER, LICENSE_EXPIRY_DATE, MAKEPA, MODELPA, NCB_STATUS, NOOF_OCCUPANTS, ODOMETER_READING, ODOMETER_READING_APPLICABLE, ODOMETER_REASON_FOR_NON_APPLICABILITY, OD_COVER_EXPIRY_DATE, OD_COVER_INCEPTION_DATE, OEM_CLAIM_NUMBER, OEM_POLICY_NUMBER_OR_COVER_NOTE_NUMBER, OWNERSHIP_TRANSFER_DATE, POLICE_REPORTOD, PREVIOUS_NCB, PREVIOUS_NCB_RATE, REFERENCE_OD_CLAIM_NUMBER, REGISTRATION_NUMBER, REPAIRER_CODE, REPAIRER_NAMEOD, RTO_CODE, SELECT_INSPECTION_ADDRESSOD, STATE_WORKSHOP, SUPPORTING_DOCUMENT_FOR_BANK_DETAILS, TP_COVER_EXPIRY_DATE, TP_COVER_INCEPTION_DATE, VAAHAN_REGISTRATION_SOURCE, VAHAN_REGISTRATION_NUMBER, VARIANT_OR_SUBTYPE, VEHICLE_LEFT_TO_REPAIRER, VEHICLE_REGISTRATION_DATE, VEHICLE_WAS_RUNNING_AT_THE_TIME_OF_ACCIDENT, WHO_WAS_DRIVING, WHO_WAS_DRIVING_, WORKSHOP_ADDRESS, WORKSHOP_CATEGORY, WORKSHOP_CITY, WORKSHOP_DETAILS, WORKSHOP_LOCATION, WORKSHOP_NAME, WORKSHOP_STATE, WORKSHOP_SUPPLIER_ID, WORKSHOP_ZONE, YEAR_OF_MANUFACTURE, YEAR_OF_MANUFACTURE_SCPA


Still used downstream (model -> dropped columns):

- `resolved_mt__clm_clmd_clmap_pv`: CLAIMNO
- `stg2_mt__clm_clmd_clmap_pv`: ACCOUNT_TYPE, ADDRESS_FOR_REFERENCE, AREACLAIM, ARE_YOU_CLAIMING_FOR_ADD_ON, BANK_BRANCH, BANK_NAME, BREAK_IN, BUSINESS_TYPE, CATASTROPHIC_EVENT_CODE, CAUSE_OF_LOSS, CHANNEL_NAME, CLAIMNO, CLAIM_COURT_PARTY_CODE, CLAIM_HANDLING_LOCATION_CODEMACT_LOCATION_CODE, CLAIM_INTIMATION_TIME, CLAIM_INTIMATION_TYPE, CLAIM_INTIMATOR_MOBILE_NUMBER, CLAIM_INTIMATOR_NAME, CLAIM_REGISTRATION_DATE, COINSURANCE_CONTRIBUTION, CORRESPONDENCE_ADDRESS, COURT_NAME_AS_PER_INTIMATION_DETAILS, COURT_TYPE, COVER_NAME, CREDITSCORE, CROSS_SELL_POLICIES_PURCHASED, CUSTOMERID, CUSTOMER_ACTIVE_PERIOD_WITH_BAGIC_IN_YEAR, CUSTOMER_DIGITAL_CLAIM_FORM_CONSENT_RECEIVED, CUSTOMER_LOCATION_BY_DISTRICT, CUSTOMER_LOCATION_BY_STATE, CUSTOMER_LOCATION_BY_TEHSIL, CUSTOMER_TAKING_POLICIES_FROM_MULTIPLE_CHANNELS, CUSTOMER_TYPE_RETAIL_OR_INSTITUTIONAL, DATE_OF_ACCIDENT, DEALER_CODE, DELAY_REASON_FOR_REGISTRATION, DESCRIPTION_OF_LOSS, DO_YOU_WANT_THIRD_PARTY_INVOLVEMNT, ENTER_DOB, FIR_GD_NUMBER, HUB_LOCATION, IFSC, INSURED_NAME, INTERMEDIARY_CODE, INTERMEDIARY_NAME, INVESTIGATIONFLAG, ISVALID, LATEST_POLICY_LINE_OF_BUSINESS, LATEST_POLICY_LOCATION_NAME_OF_POLICY_ISSUANCE, LATEST_POLICY_PRODUCT_NAME, LATEST_POLICY_SUB_CHANNNEL, LATITUDE, LONGITUDE, MICR_CODE, NAME_OF_POLICE_STATION, NAME_ON_BANK_AC, NOTIFIED_BY, NO_OF_ACTIVE_POLICIES, PA_COVER_EXPIRY_DATE, PA_COVER_INCEPTION_DATE, POLICE_REPORT_DATE, POLICE_REPORT_TIME, POLICY_EXPIRY_DATE, POLICY_INCEPTION_DATE, POLICY_STATUS, PORTAL_FLAG, PRIORITY, PRODUCTPLAN, PTPARTNERID, REASON_FOR_ILM_FLAGGING, REGISTRATION_FLAGS, RENEWAL_DATE, SCORE, SELECT_INSPECTION_ADDRESS, STATECLAIM, STREET, SUB_IMD_CODE, SUB_IMD_NAME, TIME_OF_ACCIDENT, TOTAL_INCURRED_AMOUNT_FOR_CLAIMS_RAISED_BY_CUSTOMERS, TOTAL_POLICIES_PURCHASED, TOTAL_PREMIUM_PAID, TP_INVOLVEMENT_, UNIQUE_CUSTOMER_ID
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_assessment_summary`: 64_VB_STATUS, CLAIMNO, LIVE_VIDEO_SURVEY_FLAG, ROUTE_CLAIM_THROUGH_ADVISORY_COMMITTEE, SCRUTINY_STATUS, SPOT_SURVEY, SURVEY_FLAG
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_co_ri_share`: CLAIMNO, COINSURANCE_APPLICABILITY, COINSURANCE_TYPE
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_deduction_waiver`: CLAIMNO
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_evidence`: CLAIMNO
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_fraud`: ACCEPTANCE_OF_RISK_PRIORITY, ACCEPTANCE_TO_ANALYTICAL_DESCRIPTION, ALERTDATE, ANALYTICAL_TRIGGER_FEEDBACK, CLAIMNO, ILM_TRIGGER_SELECTED
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_header`: ADD_ON_COVERS, CLAIMNO, CLAIM_LOCATION, CLAIM_REGISTRATION_LOCATION_, CLAIM_REGISTRATION_TIME, COI_STATUS, HO_ID, REQUIRED_ROAD_SIDE_ASSISTANCE, STATECLAIM
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_litigation`: CASE_FILED_BEFORE, CLAIMNO, COURT_LOCATION_AS_PER_INTIMATION_DETAILS
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_network_verification`: CLAIMNO
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_pa_detail`: CLAIMNO, DATE_OF_DEATH, PERSONAL_ACCIDENT_CLAIM_FOR
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_quality_audit`: CLAIMNO, FLAG_FOR_AUDIT
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_recovery_salvage`: CLAIMNO, DO_YOU_WANT_TO_RETAIN_SALVAGE
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_settlement`: CLAIMNO, OTS_FLAG
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_sla_tracking`: BUCKET_DESCRIPTION, CLAIMNO, CLAIM_REQUIREMENT_STATUS, EXECUTION_REQUIRED, PRIORITY_SERVICE, REASONOP, REASONTRIGGER, RISK_PRIORITY_FEEDBACK, TAT_EXCEEDED_FOR_DELAY_IN_REGISTRATION
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_survey_appointment`: CLAIMNO, SURVEY_REPORT_STATUS
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_contact_address_link`: CORRESPONDENCE_ADDRESS, CUSTOMERID, IS_THE_CORRESPONDENCE_ADDRESS_IS_SAME_AS_MENTIONED_ON_POLICY
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_correspondence`: CUSTOMERID, UNIQUE_CUSTOMER_ID
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_financial_profile`: CUSTOMERID, CUSTOMER_INCOME_SEGMENT
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_identification`: CUSTOMERID, NAME_AS_PER_PAN, UNIQUE_CUSTOMER_ID
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_individual_demographics`: CUSTOMERID, CUSTOMER_AGE_SLAB
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_risk_analytics`: CUSTOMERID, RETAIL_CUSTOMER_PROFITABILITY_FLAG_AS_PER_LOGIC_BY_ACTUARY_TEAM, UNIQUE_CUSTOMER_ID
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_policy_header`: CHANNEL_NAME
- `stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_policy_intermediary_split`: SUBCHANNEL_NAME, SUB_IMD_CODE
- `up_mt__clm_clmd_clmap_pv__aug_sat_aug_claim_exclusion_applied`: CLAIMNO
- `up_mt__clm_clmd_clmap_pv__aug_sat_aug_party_loyalty_classification`: CUSTOMERID, LOYALITY_BUCKET_BY_NOMENCLATURE, LOYALITY_BUCKET_BY_SEVERITY, LOYALTYSEVERITYFINAL, UNIQUE_CUSTOMER_ID
- `up_mt__clm_clmd_clmap_pv__sat_claim_note`: ACTION, CLAIMNO, CLAIM_STATUS_REMARK, OTHER_REMARKS
- `up_mt__clm_clmd_clmap_pv__sat_common_contact`: ALTERNATE_MOBILE_NUMBERCLAIMS, ALTERNATE_MOBILE_NUMBER_BELONGS_TO, CUSTOMERID, INSURED_MOBILE_NUMBER, UNIQUE_CUSTOMER_ID
- `up_mt__clm_clmd_clmap_pv__sat_party_identification`: CUSTOMERID, ENTER_CKYC_NO, ENTER_VOTER_ID, INSURED_AADHAR_NUMBER, INSURED_PAN_NUMBER, UNIQUE_CUSTOMER_ID

## stg_mt__clm_clmd_clmrsk_rska_properties_pv
- dropped: 0 (removed outright: 0, kept as NULL placeholder because still used: 0)
- added: ACCIDENTDEATH, ADMISSIBLE_DAYS, AUTO_ADMISSIBILITY_IF_LINKED_CLAIM_APPROVED, DATE_OF_ADMISSION, DATE_OF_DISCHARGE, DISALLOWED_DAYS, DISALLOWED_REASON, LINKED_MEDICAL_CLAIM, NUMBER_OF_SEMESTERS


## stg_mt__clm_clmd_clmcov_msd_prop_pv
- dropped: 2 (removed outright: 0, kept as NULL placeholder because still used: 2)
- added: none


Still used downstream (model -> dropped columns):

- `stg2_mt__clm_clmd_clmcov_msd_prop_pv`: COVER_TAKEN
- `stg2_mt_aug__clm_clmd_clmcov_msd_prop_pv__sat_aug_claim_benefit_head`: COVER_TAKEN
- `up_mt__clm_clmd_clmcov_msd_prop_pv__aug_sat_aug_claim_document_reminder`: 3RD_REMINDER_DATE

## stg_mt__clm_clmd_clmpay_payp_pv
- dropped: 0 (removed outright: 0, kept as NULL placeholder because still used: 0)
- added: none


## stg_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv
- dropped: 79 (removed outright: 2, kept as NULL placeholder because still used: 77)
- added: none

- removed, no downstream use: EXPENSE_PAYEE_STAKE_CODE, TDS_CLAIMANT_STAKE_CODE


Still used downstream (model -> dropped columns):

- `stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv`: ADDRESS, AWARD_AMOUNT, CLAIMANT_PARTY_CODE, CLAIMANT_STAKE_CODE, EXPENSE_PAYEE_PARTY_CODE, FRAUD_TRIGGER_TYPE, FRAUD_TYPE, INTEREST_AMOUNT, NO_PAYMENT_RELEASE_FLAG, NO_PAYMENT_RELEASE_REASON, PAN_NO, PAYMENT_DATE, PAYMENT_TYPE_INTERIMFINAL, TDS_CLAIMANT_PARTY_CODE, TDS_PAN_NUMBER
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_approval_action`: APPROVED_BY, APPROVER, APPROVEREJECT, APPROVER_REMARKS, CURRENT_STATUS, REQUESTED_BY, REQUESTOR_REMARKS
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_expense_line`: EXPENSE_FEE_HEADS, EXPENSE_FEE_HEAD_CODE, EXPENSE_PAYMENT_AMOUNT, EXPENSE_PAYMENT_APPROVED_BY, EXPENSE_PAYMENT_DATE, EXPENSE_PAYMENT_REFERENCE_NO, EXPENSE_PAYMENT_TYPE, EXPENSE_PORTAL_PAYMENT_REFERENCE_NUMBER, EXPENSE_REFERENCE_TEXT, MODE_OF_EXPENSE_PAYMENT
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_fraud`: FRAUD_APPROVER, FRAUD_APPROVER_REMARKS, FRAUD_CLASSIFICATION, FRAUD_REQUESTED_BY, SEVERITY_OF_FRAUD
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_litigation`: DEFENSE_CLASSIFICATION, DEFENSE_STATUS, DEFENSE_TRIGGER_TYPE, DEFENSE_TYPE, SEVERITY_OF_DEFENSE
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_payment_tranche`: FDR_FAVORING, FDR_PERIOD, INTEREST_AMOUNT, PAYMENT_REFERENCE_NO, PORTAL_PAYMENT_REFERENCE_NUMBER, REFERENCE_TEXT
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_provider_billing`: REVIEWED_VALUE, REVIEW_DESCRIPTION
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_settlement`: IS_INTEREST_APPLICABLE
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_fintxn_tax`: TDS_WAIVED_REASON
- `stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_party_identity`: CLAIMANT_PARTY_CODE, GUARDIAN_NAME
- `stg2_mt_up__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax`: TDS_AMOUNT, TDS_RATE
- `up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__aug_sat_aug_fintxn_tax`: TDS_CERTIFICATE, TDS_DD_PAYABLE_AT, TDS_DD_STATE, TDS_MAXIMUS_REFERENCE_NO, TDS_MODE_OF_PAYMENT, TDS_NONDEDUCTION_FLAG, TDS_NONDEDUCTION_REASON, TDS_PORTAL_PAYMENT_REFERENCE_NUMBER, TDS_SEPARATE_CHEQUE_FLAG, TDS_SEPARATE_PAYMENT_FLAG, TDS_WAIVED_FLAG, TDS_WAIVED_REASON, UGST, UGST_PERCENTAGE
- `up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax`: CGST, CGST_PERCENTAGE, GST_APPLICABILITY, IGST, IGST_PERCENTAGE, SGST, SGST_PERCENTAGE, TDS_AMOUNT, TDS_APPLICABILITY, TDS_APPLICABLE_FLAG, TDS_RATE, TOTAL_GST_PERCENTAGE


# Line-level references (model:line, dropped column, kind A=plain passthrough B=expression/key C=list entry D=select alias E=other)


## resolved_mt__clm_clmd_clmap_pv
- L27 [D] CLAIMNO: `w0_claimno_d.claimno as w0_claimno,`
- L29 [D] CLAIMNO: `w2_claimno_p2.claimno as w2_claimno,`

## stg2_mt__clm_clmd_clma_msp_msd_prop_pv
- L50 [C] FRAUD_TYPE: `- 'FRAUD_TYPE'`
- L143 [B] COVER_TAKEN: `BENEFIT_HEAD_CODE: "coalesce(nullif(trim(cover_taken), ''),'')"`
- L156 [A] COVER_TAKEN: `COVERAGE_REFERENCE: 'cover_taken'`
- L165 [A] FRAUD_TRIGGER_TYPE: `FRAUD_TRIGGER_REASON: 'fraud_trigger_type'`
- L166 [A] FRAUD_TYPE: `FRAUD_TYPE: 'fraud_type'`

## stg2_mt__clm_clmd_clmap_pv
- L121 [C] CHANNEL_NAME: `- 'CHANNEL_NAME'`
- L154 [C] REGISTRATION_FLAGS: `- 'REGISTRATION_FLAGS'`
- L210 [C] COURT_TYPE: `- 'COURT_TYPE'`
- L283 [C] CAUSE_OF_LOSS: `- 'CAUSE_OF_LOSS'`
- L288 [C] POLICE_REPORT_TIME: `- 'POLICE_REPORT_TIME'`
- L299 [C] LATITUDE: `- 'LATITUDE'`
- L300 [C] LONGITUDE: `- 'LONGITUDE'`
- L307 [C] ACCOUNT_TYPE: `- 'ACCOUNT_TYPE'`
- L308 [C] BANK_NAME: `- 'BANK_NAME'`
- L311 [C] MICR_CODE: `- 'MICR_CODE'`
- L352 [C] CROSS_SELL_POLICIES_PURCHASED: `- 'CROSS_SELL_POLICIES_PURCHASED'`
- L355 [C] LATEST_POLICY_LINE_OF_BUSINESS: `- 'LATEST_POLICY_LINE_OF_BUSINESS'`
- L356 [C] LATEST_POLICY_PRODUCT_NAME: `- 'LATEST_POLICY_PRODUCT_NAME'`
- L391 [C] POLICY_STATUS: `- 'POLICY_STATUS'`
- L429 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L430 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L431 [B] CLAIMNO: `CLAIM_BK__CLAIM_COURT_COUNTERPARTY: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(forei`
- L432 [B] CLAIMNO: `CLAIM_NK__CLAIM_COURT_COUNTERPARTY: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), `
- L435 [B] CLAIMNO: `CLAIM_PARTY_BK__CLAIM_COURT_COUNTERPARTY: "coalesce(nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nu`
- L435 [B] CLAIM_COURT_PARTY_CODE: `CLAIM_PARTY_BK__CLAIM_COURT_COUNTERPARTY: "coalesce(nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nu`
- L436 [B] CLAIMNO: `CLAIM_PARTY_NK__CLAIM_COURT_COUNTERPARTY: "'LNK_CLAIM_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(t`
- L436 [B] CLAIM_COURT_PARTY_CODE: `CLAIM_PARTY_NK__CLAIM_COURT_COUNTERPARTY: "'LNK_CLAIM_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(t`
- L437 [B] DEALER_CODE: `DISTRIBUTION_CHANNEL_BK__DEALER: "nullif(trim(case when nullif(trim(dealer_code),'') is not null then 'DEALER:' || nullif(trim(dealer_code),`
- L438 [B] DEALER_CODE: `DISTRIBUTION_CHANNEL_NK__DEALER: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(dealer_code),'') is not null then 'DEALE`
- L439 [B] INTERMEDIARY_CODE: `DISTRIBUTION_CHANNEL_BK__INTERMEDIARY: "nullif(trim(case when nullif(trim(intermediary_code),'') is not null then 'IMD:' || nullif(trim(inte`
- L440 [B] INTERMEDIARY_CODE: `DISTRIBUTION_CHANNEL_NK__INTERMEDIARY: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(intermediary_code),'') is not null`
- L445 [B] CORRESPONDENCE_ADDRESS: `LOCATION_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "nullif(trim(case when coalesce(nullif(trim(correspondence_address),''), nullif(trim(area),'')`
- L446 [B] CORRESPONDENCE_ADDRESS: `LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(correspondence_address),''), n`
- L446 [B] HUB_LOCATION: `LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(correspondence_address),''), n`
- L447 [B] STREET: `LOCATION_BK__CLAIM_CORRESPONDENCE_ADDRESS: "nullif(trim(case when coalesce(nullif(trim(street),''), nullif(trim(landmark),''), nullif(trim(s`
- L448 [B] HUB_LOCATION: `LOCATION_NK__CLAIM_CORRESPONDENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(street),''), nullif(trim(landmark`
- L448 [B] STREET: `LOCATION_NK__CLAIM_CORRESPONDENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(street),''), nullif(trim(landmark`
- L449 [B] AREACLAIM: `LOCATION_BK__CLAIM_LOSS_LOCATION: "nullif(trim(case when coalesce(nullif(trim(loss_address),''), nullif(trim(areaclaim),''), nullif(trim(sta`
- L449 [B] STATECLAIM: `LOCATION_BK__CLAIM_LOSS_LOCATION: "nullif(trim(case when coalesce(nullif(trim(loss_address),''), nullif(trim(areaclaim),''), nullif(trim(sta`
- L450 [B] AREACLAIM: `LOCATION_NK__CLAIM_LOSS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(loss_address),''), nullif(trim(areaclaim),`
- L450 [B] HUB_LOCATION: `LOCATION_NK__CLAIM_LOSS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(loss_address),''), nullif(trim(areaclaim),`
- L450 [B] STATECLAIM: `LOCATION_NK__CLAIM_LOSS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(loss_address),''), nullif(trim(areaclaim),`
- L451 [B] ADDRESS_FOR_REFERENCE: `LOCATION_BK__CLAIM_REFERENCE_ADDRESS: "nullif(trim(case when nullif(trim(address_for_reference),'') is not null then md5(upper(regexp_replac`
- L452 [B] ADDRESS_FOR_REFERENCE: `LOCATION_NK__CLAIM_REFERENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(address_for_reference),'') is not null then md5`
- L452 [B] HUB_LOCATION: `LOCATION_NK__CLAIM_REFERENCE_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(address_for_reference),'') is not null then md5`
- L453 [B] CUSTOMER_LOCATION_BY_DISTRICT: `LOCATION_BK__CUSTOMER_ANALYTICS_LOCATION: "nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), nullif(trim(customer_`
- L453 [B] CUSTOMER_LOCATION_BY_STATE: `LOCATION_BK__CUSTOMER_ANALYTICS_LOCATION: "nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), nullif(trim(customer_`
- L453 [B] CUSTOMER_LOCATION_BY_TEHSIL: `LOCATION_BK__CUSTOMER_ANALYTICS_LOCATION: "nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), nullif(trim(customer_`
- L454 [B] CUSTOMER_LOCATION_BY_DISTRICT: `LOCATION_NK__CUSTOMER_ANALYTICS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), n`
- L454 [B] CUSTOMER_LOCATION_BY_STATE: `LOCATION_NK__CUSTOMER_ANALYTICS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), n`
- L454 [B] CUSTOMER_LOCATION_BY_TEHSIL: `LOCATION_NK__CUSTOMER_ANALYTICS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), n`
- L454 [B] HUB_LOCATION: `LOCATION_NK__CUSTOMER_ANALYTICS_LOCATION: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(customer_location_by_state),''), n`
- L455 [B] SELECT_INSPECTION_ADDRESS: `LOCATION_BK__INSPECTION_ADDRESS: "nullif(trim(case when nullif(trim(select_inspection_address),'') is not null then md5(upper(regexp_replace`
- L456 [B] HUB_LOCATION: `LOCATION_NK__INSPECTION_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(select_inspection_address),'') is not null then md5(`
- L456 [B] SELECT_INSPECTION_ADDRESS: `LOCATION_NK__INSPECTION_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(select_inspection_address),'') is not null then md5(`
- L458 [B] HUB_LOCATION: `LOCATION_NK__STORED_COUNTRY: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(stored_country_code),'') is not null then 'GEO:COUNTRY:'`
- L460 [B] HUB_LOCATION: `LOCATION_NK__STORED_STATE: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(stored_state_code),'') is not null then 'GEO:STATE:' || nu`
- L461 [B] CLAIMNO: `LOSS_EVENT_BK: "nullif(trim(case when coalesce(nullif(trim(intimation_number),''), nullif(trim(claimno),'')) is not null then 'LOSSEVT:' || `
- L462 [B] CLAIMNO: `LOSS_EVENT_NK: "'HUB_LOSS_EVENT|' || (nullif(trim(case when coalesce(nullif(trim(intimation_number),''), nullif(trim(claimno),'')) is not nu`
- L463 [B] CLAIMNO: `LOSS_EVENT_BK__V2: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w2_claimno),'')) is not null then 'LOSSEVT:' || coa`
- L464 [B] CLAIMNO: `LOSS_EVENT_NK__V2: "'HUB_LOSS_EVENT|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w2_claimno),'')) is not null `
- L467 [B] HUB_LOCATION: `ORG_UNIT_BK__OPERATING_HUB: "nullif(trim(case when nullif(trim(hub_location),'') is not null then 'ORGHUB:' || nullif(trim(hub_location), ''`
- L468 [B] HUB_LOCATION: `ORG_UNIT_NK__OPERATING_HUB: "'HUB_ORG_UNIT|' || (nullif(trim(case when nullif(trim(hub_location),'') is not null then 'ORGHUB:' || nullif(tr`
- L469 [B] CUSTOMERID: `PARTY_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') `
- L470 [B] CUSTOMERID: `PARTY_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(`
- L471 [B] CUSTOMERID: `PARTY_BK__CLAIMANT_CUSTOMER: "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')"`
- L472 [B] CUSTOMERID: `PARTY_NK__CLAIMANT_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '`
- L473 [B] CLAIM_COURT_PARTY_CODE: `PARTY_BK__CLAIM_COURT_COUNTERPARTY: "nullif(trim(case when nullif(trim(claim_court_party_code),'') is not null then nullif(trim(claim_court_`
- L474 [B] CLAIM_COURT_PARTY_CODE: `PARTY_NK__CLAIM_COURT_COUNTERPARTY: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(claim_court_party_code),'') is not null then nullif(`
- L475 [B] CUSTOMERID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L475 [B] UNIQUE_CUSTOMER_ID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L476 [B] CUSTOMERID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L476 [B] UNIQUE_CUSTOMER_ID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L479 [B] PTPARTNERID: `PARTY_BK__SERVICE_PARTNER: "nullif(trim(case when nullif(trim(ptpartnerid),'') is not null then 'PTPARTNER:' || nullif(trim(ptpartnerid), ''`
- L480 [B] PTPARTNERID: `PARTY_NK__SERVICE_PARTNER: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(ptpartnerid),'') is not null then 'PTPARTNER:' || nullif(trim`
- L481 [B] SUB_IMD_CODE: `PARTY_BK__SUB_INTERMEDIARY: "nullif(trim(case when nullif(trim(sub_imd_code),'') is not null then 'IMD:' || nullif(trim(sub_imd_code), '') e`
- L482 [B] SUB_IMD_CODE: `PARTY_NK__SUB_INTERMEDIARY: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(sub_imd_code),'') is not null then 'IMD:' || nullif(trim(sub`
- L483 [B] CORRESPONDENCE_ADDRESS: `PARTY_LOCATION_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "coalesce(nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim`
- L483 [B] CUSTOMERID: `PARTY_LOCATION_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "coalesce(nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim`
- L484 [B] CORRESPONDENCE_ADDRESS: `PARTY_LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(customerid),'') is`
- L484 [B] CUSTOMERID: `PARTY_LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(customerid),'') is`
- L493 [A] NAME_ON_BANK_AC: `ACCOUNT_HOLDER_NAME: 'name_on_bank_ac'`
- L495 [E] ACCOUNT_TYPE: `ACCOUNT_TYPE: 'coalesce(account_type, bank_account_type)'`
- L496 [A] NO_OF_ACTIVE_POLICIES: `ACTIVE_POLICY_COUNT: 'no_of_active_policies'`
- L497 [E] ADDRESS_FOR_REFERENCE: `ADDRESS_LINE_1: 'coalesce(address_for_reference, correspondence_address, select_inspection_address)'`
- L497 [E] CORRESPONDENCE_ADDRESS: `ADDRESS_LINE_1: 'coalesce(address_for_reference, correspondence_address, select_inspection_address)'`
- L497 [E] SELECT_INSPECTION_ADDRESS: `ADDRESS_LINE_1: 'coalesce(address_for_reference, correspondence_address, select_inspection_address)'`
- L507 [A] BANK_NAME: `BANK_NAME: 'bank_name'`
- L508 [B] COVER_NAME: `BENEFIT_HEAD_CODE: "coalesce(nullif(trim(cover_name), ''),'')"`
- L509 [A] BANK_BRANCH: `BRANCH_NAME: 'bank_branch'`
- L510 [A] BREAK_IN: `BREAK_IN_INDICATOR: 'break_in'`
- L512 [A] CATASTROPHIC_EVENT_CODE: `CATASTROPHE_CODE: 'catastrophic_event_code'`
- L513 [A] CUSTOMER_TYPE_RETAIL_OR_INSTITUTIONAL: `CATEGORY_CODE: 'customer_type_retail_or_institutional'`
- L514 [A] CAUSE_OF_LOSS: `CAUSE_OF_LOSS: 'cause_of_loss'`
- L515 [E] CHANNEL_NAME: `CHANNEL_NAME: 'intermediary_name'`
- L515 [A] INTERMEDIARY_NAME: `CHANNEL_NAME: 'intermediary_name'`
- L528 [A] BUSINESS_TYPE: `CLASSIFICATION_VALUE: 'business_type'`
- L529 [A] CUSTOMER_DIGITAL_CLAIM_FORM_CONSENT_RECEIVED: `CONSENT_GIVEN_INDICATOR: 'customer_digital_claim_form_consent_received'`
- L536 [A] COURT_NAME_AS_PER_INTIMATION_DETAILS: `COURT_NAME: 'court_name_as_per_intimation_details'`
- L537 [A] COURT_TYPE: `COURT_TYPE: 'court_type'`
- L538 [A] PA_COVER_EXPIRY_DATE: `COVERAGE_END_DATE: 'pa_cover_expiry_date'`
- L543 [A] PA_COVER_INCEPTION_DATE: `COVERAGE_START_DATE: 'pa_cover_inception_date'`
- L545 [A] COINSURANCE_CONTRIBUTION: `CO_INSURANCE_OUR_SHARE_PERCENTAGE: 'coinsurance_contribution'`
- L547 [A] CREDITSCORE: `CREDIT_SCORE: 'creditscore'`
- L550 [A] ENTER_DOB: `DATE_OF_BIRTH: 'enter_dob'`
- L557 [A] CUSTOMER_LOCATION_BY_DISTRICT: `DISTRICT_NAME: 'customer_location_by_district'`
- L566 [E] POLICE_REPORT_DATE: `FIR_DATE: 'coalesce(police_reported_date, police_report_date)'`
- L567 [A] FIR_GD_NUMBER: `FIR_NUMBER: 'fir_gd_number'`
- L569 [A] CLAIM_INTIMATION_TIME: `FNOL_TIME: 'claim_intimation_time'`
- L570 [A] SCORE: `FRAUD_SCORE: 'score'`
- L571 [A] REASON_FOR_ILM_FLAGGING: `FRAUD_TRIGGER_REASON: 'reason_for_ilm_flagging'`
- L574 [A] CLAIM_HANDLING_LOCATION_CODEMACT_LOCATION_CODE: `HANDLING_ORG_UNIT_CODE: 'claim_handling_location_codemact_location_code'`
- L575 [A] COVER_NAME: `HEAD_DESCRIPTION: 'cover_name'`
- L578 [E] IFSC: `IFSC_CODE: 'coalesce(bank_ifsc_code, ifsc)'`
- L582 [A] CLAIM_INTIMATION_TYPE: `INTIMATION_CHANNEL: 'claim_intimation_type'`
- L584 [A] INVESTIGATIONFLAG: `INVESTIGATION_REFERRED_INDICATOR: 'investigationflag'`
- L589 [A] LATITUDE: `LATITUDE: 'latitude'`
- L594 [E] AREACLAIM: `LOCALITY: 'coalesce(area, areaclaim)'`
- L595 [A] LONGITUDE: `LONGITUDE: 'longitude'`
- L598 [A] DATE_OF_ACCIDENT: `LOSS_DATE: 'date_of_accident'`
- L599 [E] DESCRIPTION_OF_LOSS: `LOSS_DESCRIPTION: 'coalesce(description_of_loss, loss_description)'`
- L600 [A] TIME_OF_ACCIDENT: `LOSS_TIME: 'time_of_accident'`
- L601 [A] MICR_CODE: `MICR_CODE: 'micr_code'`
- L605 [A] NOTIFIED_BY: `NOTIFIED_BY_ROLE: 'notified_by'`
- L606 [E] INSURED_NAME: `PARTY_FULL_NAME: 'coalesce(insured_name, member_name, sub_imd_name)'`
- L606 [E] SUB_IMD_NAME: `PARTY_FULL_NAME: 'coalesce(insured_name, member_name, sub_imd_name)'`
- L611 [A] NAME_OF_POLICE_STATION: `POLICE_STATION_NAME: 'name_of_police_station'`
- L616 [A] POLICY_STATUS: `POLICY_STATUS: 'policy_status'`
- L630 [A] PRIORITY: `PRIORITY_CODE: 'priority'`
- L632 [A] PRODUCTPLAN: `PRODUCT_NAME: 'productplan'`
- L635 [A] CLAIM_REGISTRATION_DATE: `REGISTRATION_DATE: 'claim_registration_date'`
- L636 [A] RENEWAL_DATE: `RENEWAL_DUE_DATE: 'renewal_date'`
- L637 [A] CLAIM_INTIMATOR_MOBILE_NUMBER: `REPORTED_BY_CONTACT: 'claim_intimator_mobile_number'`
- L638 [A] CLAIM_INTIMATOR_NAME: `REPORTED_BY_NAME: 'claim_intimator_name'`
- L642 [A] POLICY_EXPIRY_DATE: `RISK_EXPIRY_DATE: 'policy_expiry_date'`
- L643 [A] POLICY_INCEPTION_DATE: `RISK_INCEPTION_DATE: 'policy_inception_date'`
- L650 [A] PORTAL_FLAG: `SELF_SERVICE_INDICATOR: 'portal_flag'`
- L656 [A] CUSTOMER_LOCATION_BY_STATE: `STATE_NAME__SAT_COMMON_ADMIN_GEOGRAPHY: 'customer_location_by_state'`
- L657 [A] STREET: `STREET_NAME: 'street'`
- L663 [A] CUSTOMER_LOCATION_BY_TEHSIL: `TALUKA_NAME: 'customer_location_by_tehsil'`
- L664 [A] TP_INVOLVEMENT_: `THIRD_PARTY_INVOLVED_INDICATOR: 'tp_involvement_'`
- L666 [A] TOTAL_INCURRED_AMOUNT_FOR_CLAIMS_RAISED_BY_CUSTOMERS: `TOTAL_CLAIM_AMOUNT: 'total_incurred_amount_for_claims_raised_by_customers'`
- L667 [A] TOTAL_POLICIES_PURCHASED: `TOTAL_POLICY_COUNT: 'total_policies_purchased'`
- L668 [A] TOTAL_PREMIUM_PAID: `TOTAL_PREMIUM_PAID_LIFETIME: 'total_premium_paid'`
- L673 [A] ARE_YOU_CLAIMING_FOR_ADD_ON: `ADD_ON_CLAIM_ELECTED_INDICATOR: 'are_you_claiming_for_add_on'`
- L675 [A] DELAY_REASON_FOR_REGISTRATION: `DELAYED_INTIMATION_REASON: 'delay_reason_for_registration'`
- L677 [A] REGISTRATION_FLAGS: `REGISTRATION_FLAGS: 'registration_flags'`
- L679 [A] DO_YOU_WANT_THIRD_PARTY_INVOLVEMNT: `THIRD_PARTY_INVOLVEMENT_INDICATOR: 'do_you_want_third_party_involvemnt'`
- L692 [A] ISVALID: `RECORD_VALID_INDICATOR: 'isvalid'`
- L696 [A] POLICE_REPORT_TIME: `POLICE_REPORT_TIME: 'police_report_time'`
- L697 [A] CROSS_SELL_POLICIES_PURCHASED: `CROSS_SELL_POLICIES_PURCHASED: 'cross_sell_policies_purchased'`
- L698 [A] CUSTOMER_ACTIVE_PERIOD_WITH_BAGIC_IN_YEAR: `CUSTOMER_ACTIVE_YEARS: 'customer_active_period_with_bagic_in_year'`
- L699 [A] LATEST_POLICY_LOCATION_NAME_OF_POLICY_ISSUANCE: `LATEST_POLICY_ISSUANCE_LOCATION_NAME: 'latest_policy_location_name_of_policy_issuance'`
- L700 [A] LATEST_POLICY_LINE_OF_BUSINESS: `LATEST_POLICY_LINE_OF_BUSINESS: 'latest_policy_line_of_business'`
- L701 [A] LATEST_POLICY_PRODUCT_NAME: `LATEST_POLICY_PRODUCT_NAME: 'latest_policy_product_name'`
- L702 [A] LATEST_POLICY_SUB_CHANNNEL: `LATEST_POLICY_SUB_CHANNEL: 'latest_policy_sub_channnel'`
- L703 [A] CUSTOMER_TAKING_POLICIES_FROM_MULTIPLE_CHANNELS: `MULTI_CHANNEL_PURCHASE_INDICATOR: 'customer_taking_policies_from_multiple_channels'`

## stg2_mt__clm_clmd_clmcov_msd_prop_pv
- L106 [B] COVER_TAKEN: `BENEFIT_HEAD_CODE: "coalesce(nullif(trim(cover_taken), ''),'')"`

## stg2_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv
- L86 [C] FRAUD_TYPE: `- 'FRAUD_TYPE'`
- L112 [C] AWARD_AMOUNT: `- 'AWARD_AMOUNT'`
- L124 [C] PAYMENT_DATE: `- 'PAYMENT_DATE'`
- L261 [B] CLAIMANT_PARTY_CODE: `CLAIM_PARTY_BK__CLAIMANT: "coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null th`
- L262 [B] CLAIMANT_PARTY_CODE: `CLAIM_PARTY_NK__CLAIMANT: "'LNK_CLAIM_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_k`
- L265 [B] EXPENSE_PAYEE_PARTY_CODE: `CLAIM_PARTY_BK__EXPENSE_PAYEE: "coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not nu`
- L266 [B] EXPENSE_PAYEE_PARTY_CODE: `CLAIM_PARTY_NK__EXPENSE_PAYEE: "'LNK_CLAIM_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(fore`
- L269 [B] TDS_CLAIMANT_PARTY_CODE: `CLAIM_PARTY_BK__TDS_DEDUCTEE: "coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not nul`
- L270 [B] TDS_CLAIMANT_PARTY_CODE: `CLAIM_PARTY_NK__TDS_DEDUCTEE: "'LNK_CLAIM_PARTY|' || (coalesce(nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(forei`
- L275 [B] ADDRESS: `LOCATION_BK__CLAIM_EXPENSE_PARTY_ADDRESS: "nullif(trim(case when nullif(trim(address),'') is not null then md5(upper(regexp_replace(trim(nul`
- L276 [B] ADDRESS: `LOCATION_NK__CLAIM_EXPENSE_PARTY_ADDRESS: "'HUB_LOCATION|' || (nullif(trim(case when nullif(trim(address),'') is not null then md5(upper(reg`
- L277 [B] CLAIMANT_PARTY_CODE: `PARTY_BK__CLAIMANT: "nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party_code), '') end),`
- L278 [B] CLAIMANT_PARTY_CODE: `PARTY_NK__CLAIMANT: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party`
- L281 [B] EXPENSE_PAYEE_PARTY_CODE: `PARTY_BK__EXPENSE_PAYEE: "nullif(trim(case when nullif(trim(expense_payee_party_code),'') is not null then nullif(trim(expense_payee_party_c`
- L282 [B] EXPENSE_PAYEE_PARTY_CODE: `PARTY_NK__EXPENSE_PAYEE: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(expense_payee_party_code),'') is not null then nullif(trim(expe`
- L285 [B] TDS_CLAIMANT_PARTY_CODE: `PARTY_BK__TDS_DEDUCTEE: "nullif(trim(case when nullif(trim(tds_claimant_party_code),'') is not null then nullif(trim(tds_claimant_party_code`
- L286 [B] TDS_CLAIMANT_PARTY_CODE: `PARTY_NK__TDS_DEDUCTEE: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(tds_claimant_party_code),'') is not null then nullif(trim(tds_cl`
- L291 [A] ADDRESS: `ADDRESS_LINE_1: 'address'`
- L301 [A] AWARD_AMOUNT: `AWARD_AMOUNT: 'award_amount'`
- L330 [A] PAYMENT_TYPE_INTERIMFINAL: `FINAL_INDICATOR: 'payment_type_interimfinal'`
- L334 [A] FRAUD_TRIGGER_TYPE: `FRAUD_TRIGGER_REASON: 'fraud_trigger_type'`
- L335 [A] FRAUD_TYPE: `FRAUD_TYPE: 'fraud_type'`
- L342 [A] NO_PAYMENT_RELEASE_FLAG: `HOLD_INDICATOR: 'no_payment_release_flag'`
- L343 [A] NO_PAYMENT_RELEASE_REASON: `HOLD_REASON: 'no_payment_release_reason'`
- L353 [A] INTEREST_AMOUNT: `INTEREST_PAID_AMOUNT: 'interest_amount'`
- L370 [E] PAN_NO: `PAN_NUMBER: 'coalesce(pan_no, tds_pan_number)'`
- L370 [E] TDS_PAN_NUMBER: `PAN_NUMBER: 'coalesce(pan_no, tds_pan_number)'`
- L374 [B] CLAIMANT_STAKE_CODE: `PARTY_ROLE_TYPE: "coalesce(nullif(trim(claimant_stake_code), ''),'')"`
- L380 [A] PAYMENT_DATE: `PAYMENT_DATE: 'payment_date'`

## stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_approval_action
- L24 [C] APPROVER_REMARKS: `- 'APPROVER_REMARKS'`
- L27 [C] REQUESTOR_REMARKS: `- 'REQUESTOR_REMARKS'`
- L33 [A] APPROVEREJECT: `APPROVAL_DECISION: 'approvereject'`
- L35 [A] APPROVER: `APPROVER_REFERENCE: 'approver'`
- L36 [A] APPROVER_REMARKS: `APPROVER_REMARKS: 'approver_remarks'`
- L38 [A] REQUESTED_BY: `REQUESTOR_REFERENCE: 'requested_by'`
- L39 [A] REQUESTOR_REMARKS: `REQUESTOR_REMARKS: 'requestor_remarks'`

## stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_benefit_head
- L39 [B] COVER_TAKEN: `BENEFIT_HEAD_CODE: "coalesce(nullif(trim(cover_taken), ''),'')"`

## stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_fraud
- L23 [C] FRAUD_APPROVER_REMARKS: `- 'FRAUD_APPROVER_REMARKS'`
- L24 [C] FRAUD_CLASSIFICATION: `- 'FRAUD_CLASSIFICATION'`
- L38 [A] FRAUD_APPROVER: `FRAUD_APPROVER_REFERENCE: 'fraud_approver'`
- L39 [A] FRAUD_APPROVER_REMARKS: `FRAUD_APPROVER_REMARKS: 'fraud_approver_remarks'`
- L40 [A] FRAUD_CLASSIFICATION: `FRAUD_CLASSIFICATION: 'fraud_classification'`
- L41 [A] FRAUD_REQUESTED_BY: `FRAUD_REFERRAL_RAISED_BY_REFERENCE: 'fraud_requested_by'`
- L42 [A] SEVERITY_OF_FRAUD: `FRAUD_SEVERITY: 'severity_of_fraud'`

## stg2_mt_aug__clm_clmd_clma_msp_msd_prop_pv__sat_aug_claim_litigation
- L20 [C] DEFENSE_CLASSIFICATION: `- 'DEFENSE_CLASSIFICATION'`
- L22 [C] DEFENSE_STATUS: `- 'DEFENSE_STATUS'`
- L23 [C] DEFENSE_TRIGGER_TYPE: `- 'DEFENSE_TRIGGER_TYPE'`
- L24 [C] DEFENSE_TYPE: `- 'DEFENSE_TYPE'`
- L30 [A] DEFENSE_CLASSIFICATION: `DEFENSE_CLASSIFICATION: 'defense_classification'`
- L31 [A] SEVERITY_OF_DEFENSE: `DEFENSE_SEVERITY: 'severity_of_defense'`
- L32 [A] DEFENSE_STATUS: `DEFENSE_STATUS: 'defense_status'`
- L33 [A] DEFENSE_TRIGGER_TYPE: `DEFENSE_TRIGGER_TYPE: 'defense_trigger_type'`
- L34 [A] DEFENSE_TYPE: `DEFENSE_TYPE: 'defense_type'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_assessment_summary
- L25 [C] SCRUTINY_STATUS: `- 'SCRUTINY_STATUS'`
- L30 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L31 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L32 [A] ROUTE_CLAIM_THROUGH_ADVISORY_COMMITTEE: `ADVISORY_COMMITTEE_REFERRAL_INDICATOR: 'route_claim_through_advisory_committee'`
- L34 [A] LIVE_VIDEO_SURVEY_FLAG: `LIVE_VIDEO_SURVEY_INDICATOR: 'live_video_survey_flag'`
- L38 [A] SCRUTINY_STATUS: `SCRUTINY_STATUS: 'scrutiny_status'`
- L39 [A] 64_VB_STATUS: `SECTION_64VB_PREMIUM_REALISATION_STATUS: 'col_64_vb_status'`
- L40 [A] SPOT_SURVEY: `SPOT_SURVEY_INDICATOR: 'spot_survey'`
- L41 [A] SURVEY_FLAG: `SURVEY_REQUIRED_INDICATOR: 'survey_flag'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_co_ri_share
- L23 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L24 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L25 [E] COINSURANCE_APPLICABILITY: `CO_INSURANCE_APPLICABLE_INDICATOR: 'coalesce(coinsurance_applicable, coinsurance_applicability)'`
- L27 [A] COINSURANCE_TYPE: `CO_INSURANCE_TYPE: 'coinsurance_type'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_deduction_waiver
- L21 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L22 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_evidence
- L22 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L23 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_fraud
- L33 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L34 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L35 [A] ALERTDATE: `ANALYTICS_ALERT_DATE: 'alertdate'`
- L36 [A] ACCEPTANCE_TO_ANALYTICAL_DESCRIPTION: `ANALYTICS_TRIGGER_DISPOSITION_DESCRIPTION: 'acceptance_to_analytical_description'`
- L37 [A] ANALYTICAL_TRIGGER_FEEDBACK: `ANALYTICS_TRIGGER_FEEDBACK: 'analytical_trigger_feedback'`
- L44 [A] ILM_TRIGGER_SELECTED: `LIFECYCLE_MANAGEMENT_TRIGGER_SELECTED: 'ilm_trigger_selected'`
- L47 [A] ACCEPTANCE_OF_RISK_PRIORITY: `RISK_ACCEPTANCE_PRIORITY: 'acceptance_of_risk_priority'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_header
- L36 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L37 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L38 [A] ADD_ON_COVERS: `ADD_ON_COVERS_CLAIMED: 'add_on_covers'`
- L39 [A] COI_STATUS: `CERTIFICATE_OF_INSURANCE_STATUS: 'coi_status'`
- L41 [A] CLAIM_LOCATION: `CLAIM_LOCATION_CODE: 'claim_location'`
- L42 [A] STATECLAIM: `CLAIM_STATE: 'stateclaim'`
- L44 [A] HO_ID: `HEAD_OFFICE_ORG_UNIT_CODE: 'ho_id'`
- L48 [A] CLAIM_REGISTRATION_LOCATION_: `REGISTRATION_ORG_UNIT_CODE: 'claim_registration_location_'`
- L49 [A] CLAIM_REGISTRATION_TIME: `REGISTRATION_TIME: 'claim_registration_time'`
- L51 [A] REQUIRED_ROAD_SIDE_ASSISTANCE: `ROADSIDE_ASSISTANCE_REQUIRED_INDICATOR: 'required_road_side_assistance'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_litigation
- L27 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L28 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L29 [A] COURT_LOCATION_AS_PER_INTIMATION_DETAILS: `COURT_LOCATION: 'court_location_as_per_intimation_details'`
- L35 [A] CASE_FILED_BEFORE: `FORUM_FILED_BEFORE: 'case_filed_before'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_network_verification
- L22 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L23 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_pa_detail
- L19 [C] DATE_OF_DEATH: `- 'DATE_OF_DEATH'`
- L26 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L27 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L28 [A] DATE_OF_DEATH: `DATE_OF_DEATH: 'date_of_death'`
- L33 [A] PERSONAL_ACCIDENT_CLAIM_FOR: `PERSONAL_ACCIDENT_CLAIMANT_REFERENCE: 'personal_accident_claim_for'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_quality_audit
- L21 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L22 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L23 [A] FLAG_FOR_AUDIT: `FLAGGED_FOR_AUDIT_INDICATOR: 'flag_for_audit'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_recovery_salvage
- L22 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L23 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L25 [A] DO_YOU_WANT_TO_RETAIN_SALVAGE: `SALVAGE_RETAINED_BY_INSURED_INDICATOR: 'do_you_want_to_retain_salvage'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_settlement
- L23 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L24 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L27 [A] OTS_FLAG: `ONE_TIME_SETTLEMENT_INDICATOR: 'ots_flag'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_sla_tracking
- L31 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L32 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L34 [A] REASONOP: `CLAIM_ACTION_REASON_CODE: 'reasonop'`
- L35 [A] EXECUTION_REQUIRED: `FURTHER_EXECUTION_REQUIRED_INDICATOR: 'execution_required'`
- L38 [A] CLAIM_REQUIREMENT_STATUS: `OUTSTANDING_REQUIREMENT_STATUS: 'claim_requirement_status'`
- L39 [A] PRIORITY_SERVICE: `PRIORITY_SERVICE_INDICATOR: 'priority_service'`
- L40 [A] TAT_EXCEEDED_FOR_DELAY_IN_REGISTRATION: `REGISTRATION_TAT_BREACH_INDICATOR: 'tat_exceeded_for_delay_in_registration'`
- L41 [A] RISK_PRIORITY_FEEDBACK: `RISK_PRIORITY_REVIEW_FEEDBACK: 'risk_priority_feedback'`
- L42 [A] REASONTRIGGER: `WORKFLOW_TRIGGER_REASON: 'reasontrigger'`
- L43 [A] BUCKET_DESCRIPTION: `WORK_BUCKET_DESCRIPTION: 'bucket_description'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_claim_survey_appointment
- L19 [C] SURVEY_REPORT_STATUS: `- 'SURVEY_REPORT_STATUS'`
- L21 [B] CLAIMNO: `CLAIM_BK: "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null t`
- L22 [B] CLAIMNO: `CLAIM_NK: "'HUB_CLAIM|' || (nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'`
- L23 [A] SURVEY_REPORT_STATUS: `SURVEY_REPORT_STATUS: 'survey_report_status'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_contact_address_link
- L24 [B] CORRESPONDENCE_ADDRESS: `PARTY_LOCATION_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "coalesce(nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim`
- L24 [B] CUSTOMERID: `PARTY_LOCATION_BK__CLAIMANT_CORRESPONDENCE_ADDRESS: "coalesce(nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim`
- L25 [B] CORRESPONDENCE_ADDRESS: `PARTY_LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(customerid),'') is`
- L25 [B] CUSTOMERID: `PARTY_LOCATION_NK__CLAIMANT_CORRESPONDENCE_ADDRESS: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(customerid),'') is`
- L29 [A] IS_THE_CORRESPONDENCE_ADDRESS_IS_SAME_AS_MENTIONED_ON_POLICY: `SAME_AS_POLICY_ADDRESS_INDICATOR: 'is_the_correspondence_address_is_same_as_mentioned_on_policy'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_correspondence
- L22 [B] CUSTOMERID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L22 [B] UNIQUE_CUSTOMER_ID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L23 [B] CUSTOMERID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L23 [B] UNIQUE_CUSTOMER_ID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_financial_profile
- L30 [B] CUSTOMERID: `PARTY_BK__CLAIMANT_CUSTOMER: "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')"`
- L31 [B] CUSTOMERID: `PARTY_NK__CLAIMANT_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '`
- L38 [A] CUSTOMER_INCOME_SEGMENT: `INCOME_SEGMENT: 'customer_income_segment'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_identification
- L36 [B] CUSTOMERID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L36 [B] UNIQUE_CUSTOMER_ID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L37 [B] CUSTOMERID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L37 [B] UNIQUE_CUSTOMER_ID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L46 [A] NAME_AS_PER_PAN: `NAME_AS_PER_IDENTIFICATION_DOCUMENT: 'name_as_per_pan'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_individual_demographics
- L38 [B] CUSTOMERID: `PARTY_BK__CLAIMANT_CUSTOMER: "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')"`
- L39 [B] CUSTOMERID: `PARTY_NK__CLAIMANT_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '`
- L40 [A] CUSTOMER_AGE_SLAB: `AGE_BAND: 'customer_age_slab'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_party_risk_analytics
- L21 [B] CUSTOMERID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L21 [B] UNIQUE_CUSTOMER_ID: `PARTY_BK__INSURED_CUSTOMER: "nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null th`
- L22 [B] CUSTOMERID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L22 [B] UNIQUE_CUSTOMER_ID: `PARTY_NK__INSURED_CUSTOMER: "'HUB_PARTY|' || (nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),''`
- L23 [A] RETAIL_CUSTOMER_PROFITABILITY_FLAG_AS_PER_LOGIC_BY_ACTUARY_TEAM: `CUSTOMER_PROFITABILITY_CLASSIFICATION: 'retail_customer_profitability_flag_as_per_logic_by_actuary_team'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_policy_header
- L48 [A] CHANNEL_NAME: `DISTRIBUTION_CHANNEL_NAME: 'channel_name'`

## stg2_mt_aug__clm_clmd_clmap_pv__sat_aug_policy_intermediary_split
- L25 [B] SUB_IMD_CODE: `INTERMEDIARY_REFERENCE_CK: "coalesce(nullif(trim(sub_imd_code), ''),'')"`
- L27 [A] SUBCHANNEL_NAME: `SUB_CHANNEL_NAME: 'subchannel_name'`

## stg2_mt_aug__clm_clmd_clmcov_msd_prop_pv__sat_aug_claim_benefit_head
- L39 [B] COVER_TAKEN: `BENEFIT_HEAD_CODE: "coalesce(nullif(trim(cover_taken), ''),'')"`
- L45 [A] COVER_TAKEN: `COVER_TAKEN_INDICATOR: 'cover_taken'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_approval_action
- L24 [C] APPROVER_REMARKS: `- 'APPROVER_REMARKS'`
- L27 [C] REQUESTOR_REMARKS: `- 'REQUESTOR_REMARKS'`
- L33 [A] APPROVEREJECT: `APPROVAL_DECISION: 'approvereject'`
- L34 [A] CURRENT_STATUS: `APPROVAL_STATUS: 'current_status'`
- L35 [E] APPROVED_BY: `APPROVER_REFERENCE: 'coalesce(approved_by, approver)'`
- L35 [E] APPROVER: `APPROVER_REFERENCE: 'coalesce(approved_by, approver)'`
- L36 [A] APPROVER_REMARKS: `APPROVER_REMARKS: 'approver_remarks'`
- L38 [A] REQUESTED_BY: `REQUESTOR_REFERENCE: 'requested_by'`
- L39 [A] REQUESTOR_REMARKS: `REQUESTOR_REMARKS: 'requestor_remarks'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_expense_line
- L20 [C] EXPENSE_FEE_HEAD_CODE: `- 'EXPENSE_FEE_HEAD_CODE'`
- L22 [C] EXPENSE_PAYMENT_AMOUNT: `- 'EXPENSE_PAYMENT_AMOUNT'`
- L24 [C] EXPENSE_PAYMENT_DATE: `- 'EXPENSE_PAYMENT_DATE'`
- L29 [C] EXPENSE_PAYMENT_TYPE: `- 'EXPENSE_PAYMENT_TYPE'`
- L35 [A] EXPENSE_FEE_HEAD_CODE: `EXPENSE_FEE_HEAD_CODE: 'expense_fee_head_code'`
- L36 [A] EXPENSE_FEE_HEADS: `EXPENSE_FEE_HEAD_DESCRIPTION: 'expense_fee_heads'`
- L37 [A] EXPENSE_PAYMENT_AMOUNT: `EXPENSE_PAYMENT_AMOUNT: 'expense_payment_amount'`
- L38 [A] EXPENSE_PAYMENT_APPROVED_BY: `EXPENSE_PAYMENT_APPROVER_REFERENCE: 'expense_payment_approved_by'`
- L39 [A] EXPENSE_PAYMENT_DATE: `EXPENSE_PAYMENT_DATE: 'expense_payment_date'`
- L40 [A] MODE_OF_EXPENSE_PAYMENT: `EXPENSE_PAYMENT_MODE: 'mode_of_expense_payment'`
- L41 [A] EXPENSE_REFERENCE_TEXT: `EXPENSE_PAYMENT_NARRATION: 'expense_reference_text'`
- L42 [A] EXPENSE_PORTAL_PAYMENT_REFERENCE_NUMBER: `EXPENSE_PAYMENT_PORTAL_REFERENCE_NUMBER: 'expense_portal_payment_reference_number'`
- L43 [A] EXPENSE_PAYMENT_REFERENCE_NO: `EXPENSE_PAYMENT_REFERENCE_NUMBER: 'expense_payment_reference_no'`
- L44 [A] EXPENSE_PAYMENT_TYPE: `EXPENSE_PAYMENT_TYPE: 'expense_payment_type'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_fraud
- L23 [C] FRAUD_APPROVER_REMARKS: `- 'FRAUD_APPROVER_REMARKS'`
- L24 [C] FRAUD_CLASSIFICATION: `- 'FRAUD_CLASSIFICATION'`
- L38 [A] FRAUD_APPROVER: `FRAUD_APPROVER_REFERENCE: 'fraud_approver'`
- L39 [A] FRAUD_APPROVER_REMARKS: `FRAUD_APPROVER_REMARKS: 'fraud_approver_remarks'`
- L40 [A] FRAUD_CLASSIFICATION: `FRAUD_CLASSIFICATION: 'fraud_classification'`
- L41 [A] FRAUD_REQUESTED_BY: `FRAUD_REFERRAL_RAISED_BY_REFERENCE: 'fraud_requested_by'`
- L42 [A] SEVERITY_OF_FRAUD: `FRAUD_SEVERITY: 'severity_of_fraud'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_litigation
- L20 [C] DEFENSE_CLASSIFICATION: `- 'DEFENSE_CLASSIFICATION'`
- L22 [C] DEFENSE_STATUS: `- 'DEFENSE_STATUS'`
- L23 [C] DEFENSE_TRIGGER_TYPE: `- 'DEFENSE_TRIGGER_TYPE'`
- L24 [C] DEFENSE_TYPE: `- 'DEFENSE_TYPE'`
- L30 [A] DEFENSE_CLASSIFICATION: `DEFENSE_CLASSIFICATION: 'defense_classification'`
- L31 [A] SEVERITY_OF_DEFENSE: `DEFENSE_SEVERITY: 'severity_of_defense'`
- L32 [A] DEFENSE_STATUS: `DEFENSE_STATUS: 'defense_status'`
- L33 [A] DEFENSE_TRIGGER_TYPE: `DEFENSE_TRIGGER_TYPE: 'defense_trigger_type'`
- L34 [A] DEFENSE_TYPE: `DEFENSE_TYPE: 'defense_type'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_payment_tranche
- L24 [C] INTEREST_AMOUNT: `- 'INTEREST_AMOUNT'`
- L33 [C] PORTAL_PAYMENT_REFERENCE_NUMBER: `- 'PORTAL_PAYMENT_REFERENCE_NUMBER'`
- L43 [A] FDR_FAVORING: `FIXED_DEPOSIT_RECEIPT_FAVOURING_NAME: 'fdr_favoring'`
- L44 [A] FDR_PERIOD: `FIXED_DEPOSIT_RECEIPT_TENURE: 'fdr_period'`
- L45 [D] INTEREST_AMOUNT: `INTEREST_AMOUNT: 'cast(null as varchar)'`
- L49 [A] REFERENCE_TEXT: `PAYMENT_NARRATION: 'reference_text'`
- L50 [A] PAYMENT_REFERENCE_NO: `PAYMENT_REFERENCE_NUMBER: 'payment_reference_no'`
- L54 [A] PORTAL_PAYMENT_REFERENCE_NUMBER: `PORTAL_PAYMENT_REFERENCE_NUMBER: 'portal_payment_reference_number'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_provider_billing
- L42 [C] REVIEW_DESCRIPTION: `- 'REVIEW_DESCRIPTION'`
- L68 [A] REVIEWED_VALUE: `REVIEWED_AMOUNT: 'reviewed_value'`
- L69 [A] REVIEW_DESCRIPTION: `REVIEW_DESCRIPTION: 'review_description'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_claim_settlement
- L25 [A] IS_INTEREST_APPLICABLE: `INTEREST_APPLICABLE_INDICATOR: 'is_interest_applicable'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_fintxn_tax
- L35 [C] TDS_WAIVED_REASON: `- 'TDS_WAIVED_REASON'`
- L57 [A] TDS_WAIVED_REASON: `TDS_WAIVED_REASON: 'TDS_WAIVED_REASON'`

## stg2_mt_aug__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_aug_party_identity
- L20 [C] GUARDIAN_NAME: `- 'GUARDIAN_NAME'`
- L25 [B] CLAIMANT_PARTY_CODE: `PARTY_BK__CLAIMANT: "nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party_code), '') end),`
- L26 [B] CLAIMANT_PARTY_CODE: `PARTY_NK__CLAIMANT: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(claimant_party_code),'') is not null then nullif(trim(claimant_party`
- L28 [A] GUARDIAN_NAME: `GUARDIAN_NAME: 'guardian_name'`

## stg2_mt_up__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax
- L28 [C] TDS_AMOUNT: `- 'TDS_AMOUNT'`
- L29 [C] TDS_RATE: `- 'TDS_RATE'`
- L45 [A] TDS_AMOUNT: `TDS_AMOUNT: 'TDS_AMOUNT'`
- L46 [A] TDS_RATE: `TDS_RATE: 'TDS_RATE'`

## up_mt__clm_clmd_clma_msp_msd_prop_pv__aug_sat_aug_document_requirement_reminder
- L30 [D] 3RD_REMINDER_DATE: `col_3rd_reminder_date as REMINDER_DATE,`
- L34 [E] 3RD_REMINDER_DATE: `where col_3rd_reminder_date is not null`

## up_mt__clm_clmd_clmap_pv__aug_sat_aug_claim_exclusion_applied
- L10 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L19 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L28 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L37 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L46 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L55 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`

## up_mt__clm_clmd_clmap_pv__aug_sat_aug_party_loyalty_classification
- L10 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L10 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L12 [D] LOYALITY_BUCKET_BY_NOMENCLATURE: `loyality_bucket_by_nomenclature as LOYALTY_BUCKET,`
- L16 [E] LOYALITY_BUCKET_BY_NOMENCLATURE: `where loyality_bucket_by_nomenclature is not null`
- L19 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L19 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L21 [D] LOYALITY_BUCKET_BY_SEVERITY: `loyality_bucket_by_severity as LOYALTY_BUCKET,`
- L25 [E] LOYALITY_BUCKET_BY_SEVERITY: `where loyality_bucket_by_severity is not null`
- L28 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L28 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L30 [D] LOYALTYSEVERITYFINAL: `loyaltyseverityfinal as LOYALTY_BUCKET,`
- L34 [E] LOYALTYSEVERITYFINAL: `where loyaltyseverityfinal is not null`

## up_mt__clm_clmd_clmap_pv__sat_claim_note
- L30 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L32 [D] ACTION: `action as ACTION_TAKEN,`
- L37 [E] ACTION: `where action is not null`
- L40 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L50 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L51 [D] CLAIM_STATUS_REMARK: `'CLAIM_STATUS_REMARK' as NOTE_SEQUENCE,`
- L53 [D] CLAIM_STATUS_REMARK: `claim_status_remark as NOTE_TEXT,`
- L57 [E] CLAIM_STATUS_REMARK: `where claim_status_remark is not null`
- L60 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L70 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L80 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L81 [D] OTHER_REMARKS: `'OTHER_REMARKS' as NOTE_SEQUENCE,`
- L83 [D] OTHER_REMARKS: `other_remarks as NOTE_TEXT,`
- L87 [E] OTHER_REMARKS: `where other_remarks is not null`
- L90 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L100 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`
- L110 [D] CLAIMNO: `nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesc`

## up_mt__clm_clmd_clmap_pv__sat_common_contact
- L50 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L68 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L86 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L104 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L104 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L122 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L122 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L140 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L140 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L158 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L162 [D] ALTERNATE_MOBILE_NUMBERCLAIMS: `alternate_mobile_numberclaims as ALTERNATE_MOBILE_NUMBER,`
- L163 [D] ALTERNATE_MOBILE_NUMBER_BELONGS_TO: `alternate_mobile_number_belongs_to as CONTACT_POINT_USAGE,`
- L173 [E] ALTERNATE_MOBILE_NUMBERCLAIMS: `where alternate_mobile_number_belongs_to is not null or alternate_mobile_numberclaims is not null`
- L173 [E] ALTERNATE_MOBILE_NUMBER_BELONGS_TO: `where alternate_mobile_number_belongs_to is not null or alternate_mobile_numberclaims is not null`
- L176 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L194 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L203 [D] INSURED_MOBILE_NUMBER: `insured_mobile_number as MOBILE_NUMBER,`
- L209 [E] INSURED_MOBILE_NUMBER: `where insured_mobile_number is not null`
- L212 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L230 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L248 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L248 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`

## up_mt__clm_clmd_clmap_pv__sat_party_identification
- L46 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L48 [D] INSURED_AADHAR_NUMBER: `insured_aadhar_number as AADHAAR_NUMBER,`
- L76 [E] INSURED_AADHAR_NUMBER: `where insured_aadhar_number is not null`
- L79 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L85 [D] ENTER_CKYC_NO: `enter_ckyc_no as CKYC_NUMBER,`
- L109 [E] ENTER_CKYC_NO: `where enter_ckyc_no is not null`
- L112 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L145 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L178 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L178 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L211 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L232 [D] INSURED_PAN_NUMBER: `insured_pan_number as PAN_NUMBER,`
- L241 [E] INSURED_PAN_NUMBER: `where insured_pan_number is not null`
- L244 [D] CUSTOMERID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L244 [D] UNIQUE_CUSTOMER_ID: `nullif(trim(case when coalesce(nullif(trim(unique_customer_id),''), nullif(trim(customerid),'')) is not null then coalesce(nullif(trim(uniqu`
- L277 [D] CUSTOMERID: `nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'') as PARTY_BK__CLAIMANT_CUSTOMER,`
- L303 [D] ENTER_VOTER_ID: `enter_voter_id as VOTER_ID_NUMBER,`
- L307 [E] ENTER_VOTER_ID: `where enter_voter_id is not null`

## up_mt__clm_clmd_clmcov_msd_prop_pv__aug_sat_aug_claim_document_reminder
- L33 [D] 3RD_REMINDER_DATE: `col_3rd_reminder_date as REMINDER_DATE,`
- L37 [E] 3RD_REMINDER_DATE: `where col_3rd_reminder_date is not null`

## up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__aug_sat_aug_fintxn_tax
- L14 [D] TDS_CERTIFICATE: `tds_certificate as TDS_CERTIFICATE_NUMBER,`
- L15 [D] TDS_DD_PAYABLE_AT: `tds_dd_payable_at as TDS_DEMAND_DRAFT_PAYABLE_AT,`
- L16 [D] TDS_DD_STATE: `tds_dd_state as TDS_DEMAND_DRAFT_STATE,`
- L17 [D] TDS_NONDEDUCTION_FLAG: `tds_nondeduction_flag as TDS_NON_DEDUCTION_INDICATOR,`
- L18 [D] TDS_NONDEDUCTION_REASON: `tds_nondeduction_reason as TDS_NON_DEDUCTION_REASON,`
- L19 [D] TDS_MODE_OF_PAYMENT: `tds_mode_of_payment as TDS_REMITTANCE_MODE,`
- L20 [D] TDS_PORTAL_PAYMENT_REFERENCE_NUMBER: `tds_portal_payment_reference_number as TDS_REMITTANCE_PORTAL_REFERENCE_NUMBER,`
- L21 [D] TDS_SEPARATE_CHEQUE_FLAG: `tds_separate_cheque_flag as TDS_SEPARATE_CHEQUE_INDICATOR,`
- L22 [D] TDS_SEPARATE_PAYMENT_FLAG: `tds_separate_payment_flag as TDS_SEPARATE_PAYMENT_INDICATOR,`
- L23 [D] TDS_MAXIMUS_REFERENCE_NO: `tds_maximus_reference_no as TDS_SOURCE_SYSTEM_REFERENCE_NUMBER,`
- L24 [D] TDS_WAIVED_FLAG: `tds_waived_flag as TDS_WAIVED_INDICATOR,`
- L25 [D] TDS_WAIVED_REASON: `tds_waived_reason as TDS_WAIVED_REASON,`
- L33 [E] TDS_CERTIFICATE: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_DD_PAYABLE_AT: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_DD_STATE: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_MAXIMUS_REFERENCE_NO: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_MODE_OF_PAYMENT: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_NONDEDUCTION_FLAG: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_NONDEDUCTION_REASON: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_PORTAL_PAYMENT_REFERENCE_NUMBER: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_SEPARATE_CHEQUE_FLAG: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_SEPARATE_PAYMENT_FLAG: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_WAIVED_FLAG: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L33 [E] TDS_WAIVED_REASON: `where tds_certificate is not null or tds_dd_payable_at is not null or tds_dd_state is not null or tds_maximus_reference_no is not null or td`
- L37 [D] UGST: `'UGST' as TAX_TYPE,`
- L51 [D] TDS_WAIVED_REASON: `cast(null as varchar) as TDS_WAIVED_REASON,`
- L52 [D] UGST: `ugst as UGST_AMOUNT,`
- L53 [D] UGST_PERCENTAGE: `ugst_percentage as UGST_RATE,`
- L59 [E] UGST: `where ugst is not null or ugst_percentage is not null`
- L59 [E] UGST_PERCENTAGE: `where ugst is not null or ugst_percentage is not null`

## up_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv__sat_fintxn_tax
- L42 [D] CGST: `cgst as CGST_AMOUNT,`
- L43 [D] CGST_PERCENTAGE: `cgst_percentage as CGST_RATE,`
- L44 [D] IGST: `igst as IGST_AMOUNT,`
- L45 [D] IGST_PERCENTAGE: `igst_percentage as IGST_RATE,`
- L47 [D] SGST: `sgst as SGST_AMOUNT,`
- L48 [D] SGST_PERCENTAGE: `sgst_percentage as SGST_RATE,`
- L49 [D] GST_APPLICABILITY: `gst_applicability as TAX_APPLICABLE_INDICATOR,`
- L52 [D] TOTAL_GST_PERCENTAGE: `total_gst_percentage as TAX_RATE,`
- L53 [D] TDS_AMOUNT: `cast(null as varchar) as TDS_AMOUNT,`
- L54 [D] TDS_RATE: `cast(null as varchar) as TDS_RATE,`
- L58 [E] CGST: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] CGST_PERCENTAGE: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] GST_APPLICABILITY: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] IGST: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] IGST_PERCENTAGE: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] SGST: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] SGST_PERCENTAGE: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L58 [E] TOTAL_GST_PERCENTAGE: `where cgst is not null or cgst_percentage is not null or gst_applicability is not null or igst is not null or igst_percentage is not null or`
- L70 [D] TDS_APPLICABILITY: `coalesce(tds_applicability, tds_applicable_flag) as TAX_APPLICABLE_INDICATOR,`
- L70 [D] TDS_APPLICABLE_FLAG: `coalesce(tds_applicability, tds_applicable_flag) as TAX_APPLICABLE_INDICATOR,`
- L74 [D] TDS_AMOUNT: `tds_amount as TDS_AMOUNT,`
- L75 [D] TDS_RATE: `tds_rate as TDS_RATE,`
- L79 [E] TDS_AMOUNT: `where tds_amount is not null or tds_applicability is not null or tds_applicable_flag is not null or tds_rate is not null`
- L79 [E] TDS_APPLICABILITY: `where tds_amount is not null or tds_applicability is not null or tds_applicable_flag is not null or tds_rate is not null`
- L79 [E] TDS_APPLICABLE_FLAG: `where tds_amount is not null or tds_applicability is not null or tds_applicable_flag is not null or tds_rate is not null`
- L79 [E] TDS_RATE: `where tds_amount is not null or tds_applicability is not null or tds_applicable_flag is not null or tds_rate is not null`
