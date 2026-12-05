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
