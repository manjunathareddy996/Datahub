{{ config(materialized='view') }}

-- MAXIMUS PARTNER wide stage() for BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW.
-- 8 key(s), 40 single-active satellite(s).

{%- set yaml_metadata -%}
source_model: 'stg_maximus__pd_prop_sp_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  LOCATION_HKEY: 'LOCATION_NK'
  ORG_UNIT_HKEY: 'ORG_UNIT_NK'
  PARTY_HKEY: 'PARTY_NK'
  POLICY_HKEY: 'POLICY_NK'
  PRODUCT_HKEY: 'PRODUCT_NK'
  PARTY_LOCATION_HKEY: 'PARTY_LOCATION_NK'
  PARTY_ROLE_HKEY: 'PARTY_ROLE_NK'
  HASHDIFF_CHANNEL_DEFINITION:
    is_hashdiff: true
    columns:
      - 'SUB_CHANNEL_CODE'
      - 'SUB_CHANNEL_EFFECTIVE_DATE'
  HASHDIFF_COMMON_ADDRESS:
    is_hashdiff: true
    columns:
      - 'ADDRESS_LINE_1'
      - 'ADDRESS_LINE_2'
      - 'ADDRESS_LINE_3'
      - 'CARE_OF_NAME'
      - 'CITY'
      - 'COUNTRY_NAME'
      - 'DISTRICT'
      - 'LANDMARK'
      - 'LOCALITY'
      - 'POSTAL_CODE'
      - 'POST_OFFICE_NAME'
      - 'STATE_NAME'
  HASHDIFF_COMMON_ADMIN_GEOGRAPHY:
    is_hashdiff: true
    columns:
      - 'CITYCLASSCODE'
      - 'UNIONTERRITORYINDICATOR'
  HASHDIFF_COMMON_CLASSIFICATION:
    is_hashdiff: true
    columns:
      - 'CATEGORY_CODE'
      - 'TIER_CODE'
      - 'CATEGORYVALUE'
      - 'HNIFLAG'
      - 'PRIVEFLAG'
      - 'PROFILECODE'
  HASHDIFF_COMMON_COMMUNICATION_PREFERENCE:
    is_hashdiff: true
    columns:
      - 'CORRESPONDENCE_LANGUAGE'
      - 'GO_GREEN_OPT_IN_INDICATOR'
      - 'PREFERRED_CHANNEL_CODE'
      - 'PREFERRED_LANGUAGE_CODE'
      - 'PREFERREDALERTMODE'
  HASHDIFF_COMMON_CONSENT:
    is_hashdiff: true
    columns:
      - 'CONSENT_GIVEN_INDICATOR'
  HASHDIFF_COMMON_CONTACT:
    is_hashdiff: true
    columns:
      - 'ALTERNATE_EMAIL_ADDRESS'
      - 'ALTERNATE_MOBILE_NUMBER'
      - 'EMAIL_ADDRESS'
      - 'FAX_NUMBER'
      - 'LANDLINE_NUMBER'
      - 'MOBILE_NUMBER'
      - 'SOCIALMEDIAHANDLE'
      - 'STD_CODE'
      - 'CONTACT_PERSON_NAME'
      - 'CONTACTVERIFICATIONREQUIREDINDICATOR'
      - 'WEBSITEURL'
  HASHDIFF_COMMON_GEO:
    is_hashdiff: true
    columns:
      - 'LATITUDE'
      - 'LONGITUDE'
      - 'REGION_CODE'
      - 'REGION_NAME'
  HASHDIFF_LNK_ROLE_AGENT:
    is_hashdiff: true
    columns:
      - 'AGENTCODE'
      - 'LICENCECATEGORY'
      - 'LICENCEEXPIRYDATE'
      - 'LICENCEISSUEDATE'
  HASHDIFF_LNK_ROLE_CUSTOMER:
    is_hashdiff: true
    columns:
      - 'CONSENTFORDATASHARINGINDICATOR'
      - 'PREFERREDCUSTOMERINDICATOR'
  HASHDIFF_LNK_ROLE_EMPLOYEE:
    is_hashdiff: true
    columns:
      - 'DEPARTMENT'
      - 'EMPLOYEE_CODE'
      - 'FUNCTION'
  HASHDIFF_LNK_ROLE_INVESTIGATOR:
    is_hashdiff: true
    columns:
      - 'SPECIALISATIONAREA'
  HASHDIFF_LNK_ROLE_NOMINEE_BENEFICIARY:
    is_hashdiff: true
    columns:
      - 'RELATIONSHIP_TO_INSURED'
      - 'NOMINEEDETAIL'
      - 'RELATEDPARTYRELATIONSHIPTYPE'
      - 'RELATIONSHIPOTHERDETAIL'
  HASHDIFF_LNK_ROLE_PROVIDER:
    is_hashdiff: true
    columns:
      - 'DEEMPANELMENTDATE'
      - 'DELISTINGDATE'
      - 'DELISTINGINDICATOR'
      - 'EMPANELMENT_DATE'
      - 'EVALUATIONDATE'
      - 'ICUNURSECOUNT'
      - 'MOUREFERENCE'
      - 'MOU_STATUS'
      - 'NABHACCREDITEDINDICATOR'
      - 'NURSETOBEDRATIO'
      - 'NURSE_TO_PATIENT_RATIO'
      - 'PROVIDERCATEGORY'
      - 'PROVIDER_CODE'
      - 'PROVIDER_TYPE'
      - 'SERVICESCOPEDESCRIPTION'
      - 'SPECIALISATION'
  HASHDIFF_LNK_ROLE_SURVEYOR:
    is_hashdiff: true
    columns:
      - 'DEPARTMENTAUTHORISED'
      - 'IRDAI_SURVEYOR_LICENCE_NUMBER'
      - 'LICENCE_CATEGORY'
  HASHDIFF_LOCATION_PROFILE:
    is_hashdiff: true
    columns:
      - 'LOCATION_NAME'
      - 'LOCATIONTYPE'
  HASHDIFF_ORG_UNIT_DEFINITION:
    is_hashdiff: true
    columns:
      - 'BRANCH_TYPE'
      - 'ORG_UNIT_NAME'
  HASHDIFF_ORG_UNIT_LICENCE:
    is_hashdiff: true
    columns:
      - 'GST_REGISTRATION_NUMBER'
  HASHDIFF_PARTY_AGENT_LICENCE_LINE:
    is_hashdiff: true
    columns:
      - 'AUTHORISEDINDICATOR'
      - 'EXAMINATION_REFERENCE'
  HASHDIFF_PARTY_AML_SCREENING:
    is_hashdiff: true
    columns:
      - 'SCREENING_STATUS'
  HASHDIFF_PARTY_BANKING:
    is_hashdiff: true
    columns:
      - 'ACCOUNT_HOLDER_NAME'
      - 'ACCOUNT_NUMBER_MASKED'
      - 'ACCOUNT_TYPE'
      - 'BANK_NAME'
      - 'BRANCH_NAME'
      - 'IFSC_CODE'
      - 'MICR_CODE'
      - 'PENNYDROPVERIFIEDINDICATOR'
      - 'PRIMARYACCOUNTINDICATOR'
  HASHDIFF_PARTY_CONSENT_MANDATE:
    is_hashdiff: true
    columns:
      - 'BANKREFERENCE'
      - 'FREQUENCY'
      - 'MANDATEREFERENCE'
      - 'MANDATESTARTDATE'
      - 'MANDATE_TYPE'
      - 'MAXIMUMAMOUNT'
  HASHDIFF_PARTY_EMPLOYMENT:
    is_hashdiff: true
    columns:
      - 'EMPLOYER_NAME'
      - 'EMPLOYMENT_STATUS'
      - 'EMPLOYERDETAILS'
      - 'INSURANCEINDUSTRYEXPERIENCEINDICATOR'
      - 'INSUREDOCCUPATIONDETAIL'
      - 'INVESTIGATIONFIELDEXPERIENCEYEARS'
      - 'OVERALLEXPERIENCEDESCRIPTION'
      - 'SKILLSETDESCRIPTION'
      - 'TOTALWORKEXPERIENCEYEARS'
      - 'TOTAL_YEARS_OF_EXPERIENCE'
  HASHDIFF_PARTY_FINANCIAL_PROFILE:
    is_hashdiff: true
    columns:
      - 'INCOME_SOURCE'
      - 'CHEQUE_RECEIPTING_BLOCKED_INDICATOR'
      - 'CHEQUE_RECEIPTING_BLOCK_REASON'
      - 'DECLAREDINCOMEAMOUNT'
      - 'INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR'
  HASHDIFF_PARTY_FRAUD_PROFILE:
    is_hashdiff: true
    columns:
      - 'FRAUD_SUSPICION_INDICATOR'
      - 'NEGATIVE_LIST_INDICATOR'
      - 'NEGATIVE_LIST_REASON'
      - 'WATCHENDDATE'
      - 'WATCH_START_DATE'
      - 'BLACKLISTDATE'
      - 'FRAUDSUSPICIONENDDATE'
      - 'FRAUD_SUSPICION_REASON'
      - 'FRAUDSUSPICIONSTARTDATE'
  HASHDIFF_PARTY_HEALTH_PROFILE:
    is_hashdiff: true
    columns:
      - 'DISABILITY_INDICATOR'
      - 'DISABILITY_PERCENTAGE'
      - 'HEIGHT'
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
      - 'WEIGHT'
      - 'DISABILITY_BODY_LOCATION'
  HASHDIFF_PARTY_HIERARCHY:
    is_hashdiff: true
    columns:
      - 'HIERARCHY_LEVEL'
      - 'REPORTING_PARENT_REFERENCE'
      - 'BRANCHMANAGERUSERIDENTIFIER'
      - 'DISTRIBUTIONCLASSIFICATION'
      - 'DISTRIBUTORCODE'
      - 'RELATIONSHIP_ASSOCIATE_EMPLOYEE_CODE'
      - 'SELLINGDEALERREFERENCE'
      - 'SERVICINGAGENTREFERENCE'
      - 'TECHNICALSECTIONCODE'
      - 'TRANSFERCASEINDICATOR'
      - 'TRANSFER_INDICATOR'
      - 'ZONECODE'
  HASHDIFF_PARTY_IDENTIFICATION:
    is_hashdiff: true
    columns:
      - 'AADHAAR_NUMBER'
      - 'AADHAAR_VERIFICATION_STATUS'
      - 'AGE_PROOF_TYPE'
      - 'CIN_NUMBER'
      - 'DRIVING_LICENCE_EXPIRY_DATE'
      - 'DRIVING_LICENCE_NUMBER'
      - 'EIA_NUMBER'
      - 'FORM60INDICATOR'
      - 'GSTIN'
      - 'GST_REGISTRATION_STATUS'
      - 'GST_TAXPAYER_TYPE'
      - 'IDENTIFICATION_EXPIRY_DATE'
      - 'IDENTIFICATION_ISSUE_DATE'
      - 'IDENTIFICATION_ISSUING_AUTHORITY'
      - 'IDENTIFICATION_NUMBER'
      - 'IDENTIFICATION_TYPE_CODE'
      - 'IDENTIFICATION_VERIFIED_INDICATOR'
      - 'INSURANCEREPOSITORYNAME'
      - 'NREGA_CARD_NUMBER'
      - 'OVD_CATEGORY'
      - 'PAN_NUMBER'
      - 'PAN_VERIFICATION_STATUS'
      - 'PASSPORTEXPIRYDATE'
      - 'PASSPORT_NUMBER'
      - 'TAN_NUMBER'
      - 'VOTER_ID_NUMBER'
      - 'ADDRESSPROOFTYPE'
      - 'EIAACCOUNTDETAILS'
      - 'EIA_AVAILABLE_INDICATOR'
      - 'EIA_CREDIT_REQUIRED_INDICATOR'
      - 'EIA_LINKED_DATE'
      - 'EIA_REQUIRED_INDICATOR'
      - 'NAMEASPERIDENTIFICATION'
      - 'OVDCATEGORYOTHERDETAIL'
      - 'PASSPORT_FILE_NUMBER'
      - 'PASSPORT_ISSUING_COUNTRY'
  HASHDIFF_PARTY_IDENTITY:
    is_hashdiff: true
    columns:
      - 'AGE'
      - 'COUNTRY_OF_BIRTH'
      - 'COUNTRY_OF_RESIDENCE'
      - 'DATE_OF_BIRTH'
      - 'DATE_OF_DEATH'
      - 'FIRST_NAME'
      - 'GENDER_CODE'
      - 'LAST_NAME'
      - 'MIDDLE_NAME'
      - 'NATIONALITY'
      - 'PARTY_FULL_NAME'
      - 'PARTY_LEGAL_NAME'
      - 'PARTY_ORIGINATION_DATE'
      - 'PARTY_STATUS'
      - 'PARTY_SUB_TYPE_CODE'
      - 'PARTY_TYPE_CODE'
      - 'SALUTATION'
      - 'BENEFICIARYNAMELIST'
      - 'BLOCKUNBLOCKSTATUS'
      - 'CLAIMAPPLICANTDATEOFBIRTH'
      - 'CLAIMAPPLICANTNAME'
      - 'CLAIMAPPLICANTSALUTATION'
      - 'COUNTRYOFCITIZENSHIP'
      - 'PARTYENDDATE'
      - 'PARTYREMARKS'
      - 'RECORDEFFECTIVEDATE'
      - 'RECORDENDDATE'
      - 'SOURCELASTMODIFIEDDATE'
      - 'STATUSREASONOTHERDETAIL'
  HASHDIFF_PARTY_INDIVIDUAL_DEMOGRAPHICS:
    is_hashdiff: true
    columns:
      - 'ANNUAL_INCOME'
      - 'DESIGNATION'
      - 'EDUCATIONAL_QUALIFICATION'
      - 'FATHER_NAME'
      - 'HIGHEST_DEGREE'
      - 'MARITAL_STATUS'
      - 'OCCUPATIONCODE'
      - 'OCCUPATION_DESCRIPTION'
      - 'SPOUSE_NAME'
      - 'VEHICLE_OWNED_INDICATOR'
      - 'YEARS_IN_CITY'
      - 'BASICQUALIFICATIONDETAILS'
      - 'BASIC_QUALIFICATION_ROLL_NUMBER'
      - 'EDUCATIONINSTITUTENAME'
      - 'FATHERORSPOUSENAME'
      - 'INCOMEBANDLOWERBOUND'
      - 'INCOMEBANDUPPERBOUND'
      - 'MARRIAGE_ANNIVERSARY_DATE'
      - 'MATRICULATIONQUALIFICATIONDETAIL'
      - 'MONTHLYGROSSINCOME'
      - 'MOTHERSMAIDENNAME'
      - 'NUMBER_OF_DAUGHTERS'
      - 'NUMBER_OF_SONS'
      - 'OCCUPATIONLIST'
      - 'OTHEROCCUPATION'
      - 'OTHERQUALIFICATION'
      - 'PERSONAL_DETAILS_DESCRIPTION'
      - 'POSTGRADUATE_QUALIFICATION'
      - 'PROFESSIONAL_QUALIFICATION'
      - 'QUALIFICATIONBOARDNAME'
      - 'QUALIFICATIONDETAIL'
      - 'QUALIFICATIONPASSINGMONTH'
      - 'UNDERGRADUATE_QUALIFICATION'
      - 'YEAR_OF_PASSING_QUALIFICATION'
  HASHDIFF_PARTY_KYC:
    is_hashdiff: true
    columns:
      - 'CKYC_NUMBER'
      - 'CKYC_REGISTRATION_STATUS'
      - 'CKYCDETAILS'
      - 'CKYCNUMBERHELDINDICATOR'
      - 'HOSPITALDOCUMENTSAVAILABLEINDICATOR'
      - 'KYCDETAIL'
      - 'KYCRELATEDDETAIL'
      - 'OPTIONAL_PROOF_OF_POSSESSION_TYPE'
      - 'PANAADHAARLINKED'
      - 'PANAPPLIEDINDICATOR'
      - 'PANAPPNO'
      - 'PRIMARY_PROOF_OF_POSSESSION_TYPE'
      - 'PROOFOFADDRESSSTATUS'
      - 'PROOFOFIDENTITYSTATUS'
      - 'REQUIREDDOCUMENTSSUBMITTEDINDICATOR'
      - 'SERVICETAXCERTIFICATESUBMITTEDINDICATOR'
  HASHDIFF_PARTY_LEGAL_PANEL:
    is_hashdiff: true
    columns:
      - 'ADVOCATE_TYPE'
      - 'BAR_COUNCIL_NAME'
      - 'BAR_ENROLMENT_NUMBER'
      - 'JUNIORS_COUNT'
      - 'PANEL_CATEGORY'
      - 'PENDINGCASESCOUNT'
      - 'AVERAGEINSURERCASEALLOCATIONCOUNT'
      - 'AVERAGETOTALCASEALLOCATIONCOUNT'
      - 'COURTBENCHNAME'
      - 'COURTNAME'
      - 'ECOURTMAPPEDINDICATOR'
      - 'MACT_CASES_HANDLED_OTHER_COMPANY_COUNT'
      - 'NOOFBRIEFS'
  HASHDIFF_PARTY_ONBOARDING_JOURNEY:
    is_hashdiff: true
    columns:
      - 'ONBOARDING_START_DATE'
      - 'PREVIOUS_EMPLOYER_NAME'
      - 'PRIOR_WORK_EXPERIENCE_YEARS'
      - 'APPLICATION_REJECTION_REASON'
      - 'APPOINTMENTLETTERISSUEDATE'
      - 'APPROVEDBYREFERENCE'
      - 'ASSIGNEDTOILMINDICATOR'
      - 'CALCULATORURNNUMBER'
      - 'CANDIDATE_BACKGROUND_DESCRIPTION'
      - 'CLAIMSTEAMRECOMMENDATION'
      - 'CLOSUREBYREFERENCE'
      - 'COMMUNICATIONSKILLSRATING'
      - 'DECLARATIONTEXT'
      - 'ENROLMENTFORMRECEIVEDINDICATOR'
      - 'GROUPCOMPANYSOURCEDINDICATOR'
      - 'INITIATEDBYREFERENCE'
      - 'INSURANCEBANKINGFINANCIALSERVICESEXPERIENCE'
      - 'MANDATORYDOCUMENTSUBMITTEDINDICATOR'
      - 'PREVIOUS_EMPLOYER_LOCATION'
      - 'PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE'
      - 'PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE'
      - 'PREVIOUSENGAGEMENTDETAIL'
      - 'PREVIOUS_NON_GENERAL_INSURER_NAME'
      - 'REASON_FOR_LEAVING_PREVIOUS_EMPLOYER'
      - 'REGISTEREDINDICATOR'
      - 'TRAINEDPRODUCTREFERENCE'
      - 'TRAININGREQUIREDINDICATOR'
  HASHDIFF_PARTY_ORGANISATION_PROFILE:
    is_hashdiff: true
    columns:
      - 'ANNUAL_TURNOVER'
      - 'BUSINESS_REGISTRATION_NUMBER'
      - 'DATE_OF_INCORPORATION'
      - 'GROUP_NAME'
      - 'INDUSTRY_CODE'
      - 'INDUSTRY_DESCRIPTION'
      - 'LEGAL_CONSTITUTION_TYPE'
      - 'MSME_CATEGORY'
      - 'MSME_INDICATOR'
      - 'NATURE_OF_BUSINESS'
      - 'NUMBEROFEMPLOYEES'
      - 'PAID_UP_CAPITAL'
      - 'PARENT_ENTITY_NAME'
      - 'ALTERNATELOCATIONDETAILS'
      - 'BUSINESS_DESCRIPTION'
      - 'BUSINESSSECTORCODE'
      - 'CLIENTGEOGRAPHY'
      - 'COORDINATINGOFFICEADDRESS'
      - 'CREDITLIMITCINNUMBER'
      - 'DEDICATEDSTAFFCOUNTFORINSURER'
      - 'DEDICATEDTEAMLEADERCOUNTFORINSURER'
      - 'GOVERNMENTBODYTYPE'
      - 'INFRASTRUCTURE_SUB_SECTOR'
      - 'OTHERRELATEDENTITIES'
      - 'OWNERSHIPTYPE'
      - 'REGISTERED_BUSINESS_TRUST_INDICATOR'
      - 'REGISTERED_COMPANY_INDICATOR'
      - 'REPRESENTED_BUSINESS_NAME'
      - 'TOTALTEAMLEADERCOUNT'
      - 'TOTALTEAMSTRENGTH'
      - 'YEAROFESTABLISHMENT'
  HASHDIFF_PARTY_PAYOUT_PROFILE:
    is_hashdiff: true
    columns:
      - 'GST_APPLICABLE_INDICATOR'
      - 'PAYOUTHOLDREASON'
      - 'TDSAPPLICABLEINDICATOR'
      - 'TDS_RATE'
      - 'DEFAULTCREDITGLACCOUNTCODE'
      - 'DEFAULTDEBITGLACCOUNTCODE'
      - 'FLOAT_ACCOUNT_ACCESS_INDICATOR'
      - 'FLOATREPLENISHMENTCONDITION'
      - 'INTERIMPAYMENTINDICATOR'
      - 'LOWER_TDS_CERTIFICATE_REFERENCE'
      - 'PAYCLAIMSCANCELMONTHLYINDICATOR'
      - 'PAYEECODE'
      - 'PAYEENAME'
      - 'PAYEETYPE'
      - 'PAYMENTDETAILSDESCRIPTION'
      - 'PAYMENT_MODE'
      - 'PAYMENTPLAN'
      - 'PAYMENTSCHEDULE'
      - 'REWARD_SCHEME_APPLICABLE_INDICATOR'
      - 'SERVICETAXAPPLICABLEINDICATOR'
      - 'TDSCERTIFICATEISSUEDATE'
      - 'TDSCERTIFICATENUMBER'
      - 'TDSCERTIFICATETYPE'
      - 'TDS_CODE'
      - 'TDS_CODE_DESCRIPTION'
      - 'TDSDETAILDESCRIPTION'
      - 'TDSSECTIONCODE'
  HASHDIFF_PARTY_RELATIONSHIP_PROFILE:
    is_hashdiff: true
    columns:
      - 'REFERREDBYREFERENCE'
      - 'EMPLOYEERELATIONSHIPDETAIL'
      - 'EXISTINGCUSTOMERINDICATOR'
      - 'GROUPCOMPANYRELATIONSHIPDECLARATION'
      - 'HNIRELATIONSHIPDETAIL'
      - 'PRIVERELATIONSHIPDETAIL'
      - 'REFERENCECODE'
      - 'REFERENCENAME'
      - 'RELATEDTOINSURERGROUPINDICATOR'
      - 'RELATIONSHIPOWNERMANAGERNAME'
      - 'TRANSACTSWITHOTHEROFFICEINDICATOR'
  HASHDIFF_PRODUCT_DEFINITION:
    is_hashdiff: true
    columns:
      - 'PRODUCT_DESCRIPTION'
  HASHDIFF_PROVIDER_BANKING:
    is_hashdiff: true
    columns:
      - 'CREDITPERIOD'
      - 'ADVANCEAMOUNT'
      - 'ADVANCEPAYMENTAPPLICABLEINDICATOR'
      - 'ADVANCEPAYMENTENDDATE'
      - 'ADVANCEPAYMENTSTARTDATE'
      - 'BANKACCOUNTDETAILTEXT'
      - 'CHARGEFILEREFERENCE'
      - 'CREDITCARDACCEPTEDINDICATOR'
      - 'CREDITLIMITAMOUNT'
      - 'CREDITTERMSDETAIL'
      - 'DEDUCTCLAIMSINDICATOR'
      - 'ZEROCHARGEBACKPROGRAMMEENROLLEDINDICATOR'
  HASHDIFF_PROVIDER_QUALITY:
    is_hashdiff: true
    columns:
      - 'AVERAGECLAIMAMOUNT'
      - 'CLAIMVOLUME'
      - 'QUALITY_RATING'
      - 'ASSESSMENTERRORDESCRIPTION'
      - 'ASSESSMENTREPORTQUALITYSCORE'
      - 'AVERAGE_ADMISSION_TIME'
      - 'AVERAGE_DISCHARGE_TIME'
      - 'AVERAGELENGTHOFSTAYMEDICALCASES'
      - 'AVERAGELENGTHOFSTAYSURGICALCASES'
      - 'BED_OCCUPANCY_RATE'
      - 'CERTIFICATIONNUMBER'
      - 'CERTIFICATIONTYPE'
      - 'CITYSCORE'
      - 'CSECTIONRATE'
      - 'DISCOUNTSCORE'
      - 'DISCREPANCYNOTED'
      - 'EMPANELMENTRECOMMENDATION'
      - 'EVALUATIONLOGINFORMATION'
      - 'EVALUATIONRECOMMENDATION'
      - 'EVALUATIONREPORTREFERENCE'
      - 'ILMREVIEWFEEDBACK'
      - 'ILMREVIEWREMARKS'
      - 'MEDICALRECORDSCODINGPROCEDURE'
      - 'MONTHLYCASEVOLUMEOTHERINDUSTRYDEDICATED'
      - 'MONTHLYCASEVOLUMEOTHERINDUSTRYTOTAL'
      - 'MONTHLYCASEVOLUMEOTHERINSURERDEDICATED'
      - 'MONTHLYCASEVOLUMEOTHERINSURERTOTAL'
      - 'PROACTIVEDECISIONMAKINGSCORE'
      - 'PROVIDERGRADE'
      - 'PROVIDERQUALIFIER'
      - 'QRSEVALUATIONDATE'
      - 'QRSSTATUS'
      - 'QRSTYPE'
      - 'QUALITYCHECKSTAFFCOUNTDEDICATED'
      - 'QUALITYCHECKSTAFFCOUNTTOTAL'
      - 'REGIONALCOORDINATORREMARK'
      - 'REGULARMEDICALAUDITINDICATOR'
      - 'REPAIRERCONDUCTFEEDBACK'
      - 'SITEVISITCONDUCTEDBY'
      - 'SITEVISITCONDUCTEDINDICATOR'
      - 'SITEVISITDATE'
  HASHDIFF_PROVIDER_TARIFF:
    is_hashdiff: true
    columns:
      - 'DISCOUNT_PERCENTAGE'
      - 'EFFECTIVE_DATE'
      - 'EXPIRY_DATE'
      - 'NEGOTIATEDINDICATOR'
      - 'PACKAGE_RATE'
      - 'ROOMCATEGORY'
      - 'SERVICE_DESCRIPTION'
      - 'TARIFF_RATE'
      - 'TARIFFTIER'
      - 'DELAYEDSUBMISSIONDISCOUNTAPPLICABLEINDICATOR'
      - 'DISCOUNTANDLOADINGTERMS'
      - 'DISCOUNTTYPE'
      - 'FLATRATEBASISINDICATOR'
      - 'HOSPITALSPECIFICBILLITEMCODE'
      - 'NEGOTIATIONENDDATE'
      - 'NEGOTIATIONREMARKS'
      - 'NEGOTIATIONSTARTDATE'
      - 'PACKAGEACCEPTANCEDATE'
      - 'PACKAGETYPE'
      - 'STEPDOWNAPPLICABLEINDICATOR'
      - 'SURCHARGEPERCENTAGE'
      - 'TARIFFDOCUMENTREFERENCE'
      - 'TARIFFDOCUMENTSAVAILABLEINDICATOR'
      - 'TARIFFLINEREMARKS'
      - 'TARIFFMASTERUPLOADEDINDICATOR'
      - 'TARIFFSTANDARDISEDINDICATOR'
derived_columns:
  DISTRIBUTION_CHANNEL_BK: "agent_channel"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (agent_channel)"
  LOCATION_BK: "case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end"
  LOCATION_NK: "'HUB_LOCATION|' || (case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end)"
  ORG_UNIT_BK: "branch_code"
  ORG_UNIT_NK: "'HUB_ORG_UNIT|' || (branch_code)"
  PARTY_BK: "bagic_employee_code"
  PARTY_NK: "'HUB_PARTY|' || (bagic_employee_code)"
  POLICY_BK: "pa_policy"
  POLICY_NK: "'HUB_POLICY|' || (pa_policy)"
  PRODUCT_BK: "product_code"
  PRODUCT_NK: "'HUB_PRODUCT|' || (product_code)"
  PARTY_LOCATION_BK: "foreign_key"
  PARTY_LOCATION_NK: "'LNK_PARTY_LOCATION|' || (foreign_key)"
  PARTY_ROLE_BK: "foreign_key"
  PARTY_ROLE_NK: "'LNK_PARTY_ROLE|' || (foreign_key)"
  SUB_CHANNEL_CODE: "sub_channel"
  SUB_CHANNEL_EFFECTIVE_DATE: "(sub_channel_effective_date)::timestamp_ntz"
  CARE_OF_NAME: "addressee"
  CITY: "coalesce(correspondence_local_address_city_town_village, current_permanent_overseas_address_city_town_village)"
  COUNTRY_NAME: "coalesce(correspondence_local_address_country, country, current_permanent_overseas_address_country)"
  DISTRICT: "correspondence_local_address_district"
  ADDRESS_LINE_1: "coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1, our_office_address)"
  ADDRESS_LINE_2: "coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2)"
  ADDRESS_LINE_3: "coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3)"
  STATE_NAME: "coalesce(correspondence_local_address_state, current_permanent_overseas_address_state_ut)"
  POSTAL_CODE: "coalesce(current_permanent_overseas_address_pin_code, local_address_pin_code)"
  POST_OFFICE_NAME: "cast(null as varchar)"
  LOCALITY: "cast(null as varchar)"
  LANDMARK: "cast(null as varchar)"
  CITYCLASSCODE: "city_class"
  CATEGORY_CODE: "category"
  TIER_CODE: "tier_level"
  CORRESPONDENCE_LANGUAGE: "communication_and_preferred_language"
  GO_GREEN_OPT_IN_INDICATOR: "epolicy_required"
  PREFERRED_LANGUAGE_CODE: "party_language"
  PREFERRED_CHANNEL_CODE: "preferred_mode_of_communication"
  CONSENT_GIVEN_INDICATOR: "customer_consent"
  EMAIL_ADDRESS: "coalesce(administrator_email_id, billing_persons_email_id, ceo_email_id, finance_officer_email_id, marketing_head_email_id, medical_director_email_id, medical_superintendent_email_id)"
  MOBILE_NUMBER: "coalesce(administrator_mobile_no, billing_persons_mobile_no, ceo_mobile_no, claim_mobile_number, contact_person_mobile_no_1, contact_person_mobile_no_2, finance_officer_mobile_number, marketing_head_mobile_no, medical_director_mobile_no, medical_superintendent_mobile_no, registered_mobile_number)"
  ALTERNATE_MOBILE_NUMBER: "alternate_mob_numberlandline_number"
  LANDLINE_NUMBER: "coalesce(company_contact, emergency_phone_number_val, landline_no, phone_detailsdfadvocate, phone_detailshcadvocate, phone_detailslawyer, phone_detailsretainer, phone_detailsstadvocate, phone_detailstradvocate, phone_no_1, phone_no_2)"
  STD_CODE: "std_code"
  SOCIALMEDIAHANDLE: "cast(null as varchar)"
  FAX_NUMBER: "cast(null as varchar)"
  ALTERNATE_EMAIL_ADDRESS: "cast(null as varchar)"
  REGION_NAME: "area"
  LATITUDE: "latitude"
  LONGITUDE: "longitude"
  REGION_CODE: "region"
  AGENTCODE: "irda_code"
  LICENCEEXPIRYDATE: "license_expiry_date"
  LICENCEISSUEDATE: "license_issue_date"
  LICENCECATEGORY: "sur_license_type"
  LICENCE_CATEGORY: "sur_license_type"
  CONSENTFORDATASHARINGINDICATOR: "customer_consent_for_data_sharing"
  PREFERREDCUSTOMERINDICATOR: "priority_customer"
  DEPARTMENT: "department"
  EMPLOYEE_CODE: "employee_code"
  FUNCTION: "function"
  SPECIALISATIONAREA: "investigation_skills"
  RELATIONSHIP_TO_INSURED: "nominee_relationship"
  DEEMPANELMENTDATE: "(deempanel_date)::timestamp_ntz"
  DELISTINGINDICATOR: "delisted"
  DELISTINGDATE: "(delisted_date)::timestamp_ntz"
  EMPANELMENT_DATE: "(empanel_date)::timestamp_ntz"
  EVALUATIONDATE: "(evaluation_date)::timestamp_ntz"
  SPECIALISATION: "medical_speciality"
  MOUREFERENCE: "mou_documents"
  MOU_STATUS: "mou_status"
  NABHACCREDITEDINDICATOR: "nabh_certified"
  ICUNURSECOUNT: "no_of_qualified_nurses_available_exclusively_in_icu_taking_all_the_shifts_together"
  NURSETOBEDRATIO: "nursebed_ratio_no_of_qualified_and_registered_nurses_gnm_post_bsc_bsc_msc_nursing_as_proportion_of_occupied_beds"
  PROVIDERCATEGORY: "provider_category"
  SERVICESCOPEDESCRIPTION: "scope_of_supplier"
  NURSE_TO_PATIENT_RATIO: "span_of_control_nurse_to_patient"
  PROVIDER_CODE: "supplier_id"
  PROVIDER_TYPE: "type_of_provider"
  DEPARTMENTAUTHORISED: "surveyor_department"
  IRDAI_SURVEYOR_LICENCE_NUMBER: "sur_license_no"
  LOCATION_NAME: "location"
  LOCATIONTYPE: "cast(null as varchar)"
  ORG_UNIT_NAME: "branch_name"
  BRANCH_TYPE: "branch_type"
  GST_REGISTRATION_NUMBER: "bagic_gstin"
  EXAMINATION_REFERENCE: "examinations_details_for_irda_code"
  AUTHORISEDINDICATOR: "cast(null as varchar)"
  SCREENING_STATUS: "aml_verification_status"
  ACCOUNT_TYPE: "account_category_code"
  ACCOUNT_NUMBER_MASKED: "coalesce(account_no, owner_acct)"
  BANK_NAME: "cast(null as varchar)"
  BRANCH_NAME: "cast(null as varchar)"
  PENNYDROPVERIFIEDINDICATOR: "cast(null as varchar)"
  ACCOUNT_HOLDER_NAME: "cast(null as varchar)"
  PRIMARYACCOUNTINDICATOR: "cast(null as varchar)"
  MICR_CODE: "cast(null as varchar)"
  IFSC_CODE: "cast(null as varchar)"
  FREQUENCY: "frequency"
  BANKREFERENCE: "cast(null as varchar)"
  MANDATE_TYPE: "cast(null as varchar)"
  MAXIMUMAMOUNT: "cast(null as varchar)"
  MANDATEREFERENCE: "cast(null as varchar)"
  MANDATESTARTDATE: "cast(null as timestamp_ntz)"
  EMPLOYMENT_STATUS: "employee_status"
  EMPLOYER_NAME: "employer_name"
  INCOME_SOURCE: "income_source"
  NEGATIVE_LIST_INDICATOR: "blacklisted"
  WATCH_START_DATE: "blacklisted_effective_date"
  WATCHENDDATE: "(blacklisted_expiry_date)::timestamp_ntz"
  NEGATIVE_LIST_REASON: "blacklist_details"
  FRAUD_SUSPICION_INDICATOR: "suspected_fraud"
  DISABILITY_PERCENTAGE: "disability_percentage"
  PRE_EXISTING_DISEASE_DESCRIPTION: "disease_name"
  HEIGHT: "height"
  DISABILITY_INDICATOR: "physically_challenged"
  WEIGHT: "weight"
  HIERARCHY_LEVEL: "level"
  REPORTING_PARENT_REFERENCE: "parent_party_code"
  IDENTIFICATION_NUMBER: "coalesce(aadhaar_enrollment_no, abha_id, existing_partner_id, hospital_id, identifier, id_number, partner_ref, registration_no, sepz_registration_no, sez_registration_no, service_tax_no, rohini_code, vid)"
  AADHAAR_NUMBER: "aadhaar_number"
  IDENTIFICATION_ISSUE_DATE: "coalesce(address_proof_effective_date, driving_license_issue_date, gstin_issuance_dt, identification_proof_effective_date, passport_issue_date, sepz_registration_date, sez_registration_date)"
  CIN_NUMBER: "cin_number"
  IDENTIFICATION_VERIFIED_INDICATOR: "coalesce(claim_poa_status, claim_poi_status, e_insurance_demat_account_verified, poa_driving_license_status, poa_nrega_job_card_status, poa_passport_status)"
  GST_TAXPAYER_TYPE: "taxpayer_type"
  IDENTIFICATION_EXPIRY_DATE: "coalesce(date_of_expiry, expiry_date, sez_expiry_date)"
  AGE_PROOF_TYPE: "dob_proof"
  DRIVING_LICENCE_EXPIRY_DATE: "driving_license_expiry_date"
  DRIVING_LICENCE_NUMBER: "driving_license_number"
  IDENTIFICATION_ISSUING_AUTHORITY: "driving_license_place_of_issue"
  EIA_NUMBER: "eia_number"
  GSTIN: "gstinuin"
  GST_REGISTRATION_STATUS: "gstn_regn_status"
  IDENTIFICATION_TYPE_CODE: "coalesce(identification_proof, id_type, id_type1)"
  INSURANCEREPOSITORYNAME: "insurance_repository_code"
  PAN_NUMBER: "pan_no"
  NREGA_CARD_NUMBER: "nrega_job_card"
  PASSPORTEXPIRYDATE: "(passport_expiry_date)::timestamp_ntz"
  PASSPORT_NUMBER: "passport_number"
  AADHAAR_VERIFICATION_STATUS: "poa_aadhar_card_status"
  PAN_VERIFICATION_STATUS: "poi_pan_card_status"
  FORM60INDICATOR: "poi_form_60_status"
  OVD_CATEGORY: "proof_of_address_submitted_for_current_permanent_overseas_address"
  TAN_NUMBER: "tan_number"
  VOTER_ID_NUMBER: "voter_id"
  AGE: "age"
  PARTY_FULL_NAME: "coalesce(bagic_employee_name, beneficiary_name, hospital_name)"
  COUNTRY_OF_BIRTH: "country_of_birth"
  COUNTRY_OF_RESIDENCE: "country_of_residence"
  PARTY_ORIGINATION_DATE: "(creation_date)::timestamp_ntz"
  DATE_OF_BIRTH: "(date_of_birth)::timestamp_ntz"
  DATE_OF_DEATH: "(date_of_death)::timestamp_ntz"
  PARTY_LEGAL_NAME: "firms_name"
  FIRST_NAME: "first_name"
  GENDER_CODE: "gender"
  LAST_NAME: "last_name"
  MIDDLE_NAME: "middle_name"
  NATIONALITY: "nationality"
  PARTY_SUB_TYPE_CODE: "partner_type"
  PARTY_STATUS: "status"
  PARTY_TYPE_CODE: "cast(null as varchar)"
  SALUTATION: "cast(null as varchar)"
  EDUCATIONAL_QUALIFICATION: "educational_qualification"
  DESIGNATION: "designation"
  VEHICLE_OWNED_INDICATOR: "do_you_have_2_wheeler4_wheeler"
  FATHER_NAME: "father_name"
  HIGHEST_DEGREE: "highest_qualification_details"
  MARITAL_STATUS: "marital_status"
  ANNUAL_INCOME: "monthly_income"
  YEARS_IN_CITY: "number_of_years_residing_in_the_city_of_residence"
  OCCUPATIONCODE: "occupation"
  OCCUPATION_DESCRIPTION: "primary_profession"
  SPOUSE_NAME: "spouse_name"
  CKYCNUMBER: "ckyc_number"
  CKYC_NUMBER: "ckyc_number"
  CKYC_REGISTRATION_STATUS: "ckyc_status"
  PANEL_CATEGORY: "category_of_appointment"
  BAR_COUNCIL_NAME: "enrolled_with_name_of_state_bar_association"
  BAR_ENROLMENT_NUMBER: "enrollment_id"
  PENDINGCASESCOUNT: "no_of_current_cases"
  JUNIORS_COUNT: "no_of_juniors"
  ADVOCATE_TYPE: "type_of_lawyer"
  ONBOARDING_START_DATE: "(application_date)::timestamp_ntz"
  PRIOR_WORK_EXPERIENCE_YEARS: "experiencein_yrs"
  PREVIOUS_EMPLOYER_NAME: "previous_company_name"
  ANNUAL_TURNOVER: "annual_turnover"
  NATURE_OF_BUSINESS: "business_type"
  BUSINESS_REGISTRATION_NUMBER: "company_no"
  DATE_OF_INCORPORATION: "(date_of_registration_or_incorporation)::timestamp_ntz"
  GROUP_NAME: "global_co_name"
  INDUSTRY_CODE: "industry_code"
  INDUSTRY_DESCRIPTION: "industry_type"
  LEGAL_CONSTITUTION_TYPE: "legal_constitution"
  NUMBEROFEMPLOYEES: "staff_strength_total"
  MSME_INDICATOR: "msme_applicable"
  MSME_CATEGORY: "msme_classification"
  PAID_UP_CAPITAL: "paid_up_capital"
  PARENT_ENTITY_NAME: "parent_co"
  GST_APPLICABLE_INDICATOR: "gst_payment_flag"
  PAYOUTHOLDREASON: "hold_payment_info"
  TDS_RATE: "cast(null as varchar)"
  TDSAPPLICABLEINDICATOR: "cast(null as varchar)"
  REFERREDBYREFERENCE: "referral_by"
  PRODUCT_DESCRIPTION: "product_details"
  CREDITPERIOD: "credit_days"
  CLAIMVOLUME: "average_claims"
  AVERAGECLAIMAMOUNT: "claims_size"
  QUALITY_RATING: "overall_rating"
  TARIFFTIER: "coalesce(bagic_package_class, package_class)"
  TARIFF_RATE: "coalesce(cd_or_photo_charges, labor_ot, labor_rate, neuro_icu_charges, parts_rate, per_visit_charges_outside_city_limit, per_visit_charges_within_city_limit, private, semi_private_room_ac, semi_private_room_non_ac, singleprivate_room_ac, singleprivate_room_non_ac, rate_per_km, service_charge, single_deluxe_room, special_rate, special_tariff, suite, triple_sharing_ac, triple_sharing_non_ac)"
  NEGOTIATEDINDICATOR: "coalesce(cost_negotiation, special_rate_applicable, special_tariff_applicable)"
  EXPIRY_DATE: "(coalesce(cost_negotiation_end_date, package_expiry_date, step_down_option_for_room_rent_end_date))::timestamp_ntz"
  EFFECTIVE_DATE: "(coalesce(cost_negotiation_start_date, step_down_option_for_room_rent_start_date))::timestamp_ntz"
  DISCOUNT_PERCENTAGE: "coalesce(discount_on_services, discount_percentage, early_payment_offer, msrp_less_)"
  ROOMCATEGORY: "coalesce(hospital_room_master, other_room, rooms_allowed_for_step_down, type_of_room_applicable)"
  SERVICE_DESCRIPTION: "coalesce(medicine_name, service_name)"
  PACKAGE_RATE: "package_rate"
  PREFERREDALERTMODE: "preferred_mode_of_alert"
  CHEQUE_RECEIPTING_BLOCKED_INDICATOR: "cheque_receipting_blocked"
  CHEQUE_RECEIPTING_BLOCK_REASON: "remarks_for_cheque_receipting_blocked"
  DECLAREDINCOMEAMOUNT: "income2"
  INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR: "filed_it_last_2_years"
  BLACKLISTDATE: "(date_of_blacklisting)::timestamp_ntz"
  FRAUDSUSPICIONENDDATE: "(suspected_fraud_expiry_date)::timestamp_ntz"
  FRAUD_SUSPICION_REASON: "reason_suspected_fraud"
  FRAUDSUSPICIONSTARTDATE: "(suspected_fraud_effective_date)::timestamp_ntz"
  ADDRESSPROOFTYPE: "address_proof"
  EIAACCOUNTDETAILS: "eia_details"
  EIA_AVAILABLE_INDICATOR: "eia_available"
  EIA_CREDIT_REQUIRED_INDICATOR: "eia_credit_required"
  EIA_LINKED_DATE: "eia_when_linked"
  EIA_REQUIRED_INDICATOR: "eia_required"
  NAMEASPERIDENTIFICATION: "coalesce(name_as_per_aadhaar, name_as_per_ckyc, name_as_per_pan)"
  OVDCATEGORYOTHERDETAIL: "proof_of_address_submitted_for_current_permanent_overseas_addressothers"
  PASSPORT_FILE_NUMBER: "passport_file_no"
  PASSPORT_ISSUING_COUNTRY: "passport_issue_country"
  BENEFICIARYNAMELIST: "beneficiary_names"
  BLOCKUNBLOCKSTATUS: "blockunblock_status"
  CLAIMAPPLICANTDATEOFBIRTH: "(claim_applicant_dob)::timestamp_ntz"
  CLAIMAPPLICANTNAME: "claim_applicant_name"
  CLAIMAPPLICANTSALUTATION: "claim_applicant_name_prefix"
  COUNTRYOFCITIZENSHIP: "country_of_citizenship"
  PARTYENDDATE: "cast(null as timestamp_ntz)"
  PARTYREMARKS: "additional_remarks"
  RECORDEFFECTIVEDATE: "(effective_date)::timestamp_ntz"
  RECORDENDDATE: "(end_date)::timestamp_ntz"
  SOURCELASTMODIFIEDDATE: "cast(null as timestamp_ntz)"
  STATUSREASONOTHERDETAIL: "other_reasons"
  BASICQUALIFICATIONDETAILS: "basic_qualifications_details"
  BASIC_QUALIFICATION_ROLL_NUMBER: "roll_no_for_basic_qualification"
  EDUCATIONINSTITUTENAME: "institute_name"
  FATHERORSPOUSENAME: "fatherspouse_name"
  INCOMEBANDLOWERBOUND: "cast(null as varchar)"
  INCOMEBANDUPPERBOUND: "cast(null as varchar)"
  MARRIAGE_ANNIVERSARY_DATE: "(date_of_marriage)::timestamp_ntz"
  MATRICULATIONQUALIFICATIONDETAIL: "matriculat"
  MONTHLYGROSSINCOME: "monthly_gross_income"
  MOTHERSMAIDENNAME: "mothers_maiden_name"
  NUMBER_OF_DAUGHTERS: "number_of_daughters"
  NUMBER_OF_SONS: "number_of_son"
  OCCUPATIONLIST: "occupation_list"
  OTHEROCCUPATION: "other_occupation"
  OTHERQUALIFICATION: "other_qualification"
  PERSONAL_DETAILS_DESCRIPTION: "personal_details"
  POSTGRADUATE_QUALIFICATION: "postgrad"
  PROFESSIONAL_QUALIFICATION: "professional_qualification"
  QUALIFICATIONBOARDNAME: "board_name_for_basic_qualification"
  QUALIFICATIONDETAIL: "qualification_details"
  QUALIFICATIONPASSINGMONTH: "month_of_passing"
  UNDERGRADUATE_QUALIFICATION: "undergrad"
  YEAR_OF_PASSING_QUALIFICATION: "year_of_passing"
  AVERAGEINSURERCASEALLOCATIONCOUNT: "average_bagic_allocationfor_bagic"
  AVERAGETOTALCASEALLOCATIONCOUNT: "average_bagic_allocationtotal"
  COURTBENCHNAME: "court_bench_name"
  COURTNAME: "court_name"
  ECOURTMAPPEDINDICATOR: "mapped_with_ecourt"
  MACT_CASES_HANDLED_OTHER_COMPANY_COUNT: "no_of_mact_case_handled_other_company"
  NOOFBRIEFS: "no_of_briefs"
  APPLICATION_REJECTION_REASON: "rejected_reason"
  APPOINTMENTLETTERISSUEDATE: "(date_of_issue_of_appointment)::timestamp_ntz"
  APPROVEDBYREFERENCE: "approved_by"
  ASSIGNEDTOILMINDICATOR: "assign_to_ilm"
  CALCULATORURNNUMBER: "calculator_urn_number"
  CANDIDATE_BACKGROUND_DESCRIPTION: "background_of_candidate"
  CLAIMSTEAMRECOMMENDATION: "claims_team_recommendation"
  CLOSUREBYREFERENCE: "closure_by"
  COMMUNICATIONSKILLSRATING: "communication_skills"
  DECLARATIONTEXT: "declaration"
  ENROLMENTFORMRECEIVEDINDICATOR: "investigator_enrollment_form"
  GROUPCOMPANYSOURCEDINDICATOR: "search_from_gc"
  INITIATEDBYREFERENCE: "initiated_by"
  INSURANCEBANKINGFINANCIALSERVICESEXPERIENCE: "insurancebankingfinancial_experience"
  MANDATORYDOCUMENTSUBMITTEDINDICATOR: "mandatory_document"
  PREVIOUS_EMPLOYER_LOCATION: "previous_company_location"
  PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE: "previous_company_parent_imd_code"
  PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE: "previous_company_parent_subimd_code"
  PREVIOUSENGAGEMENTDETAIL: "previous_details"
  PREVIOUS_NON_GENERAL_INSURER_NAME: "name_of_nongeneral_insurer_worked_for"
  REASON_FOR_LEAVING_PREVIOUS_EMPLOYER: "reason_for_leaving_remarks"
  REGISTEREDINDICATOR: "register_flag"
  TRAINEDPRODUCTREFERENCE: "which_product_training"
  TRAININGREQUIREDINDICATOR: "requirement_of_training"
  DEFAULTCREDITGLACCOUNTCODE: "cast(null as varchar)"
  DEFAULTDEBITGLACCOUNTCODE: "cast(null as varchar)"
  FLOAT_ACCOUNT_ACCESS_INDICATOR: "agent_float_access"
  FLOATREPLENISHMENTCONDITION: "nf_balance_will_be_replenished_after_clearance_of_receipts"
  INTERIMPAYMENTINDICATOR: "interim_payment"
  LOWER_TDS_CERTIFICATE_REFERENCE: "lower_tds_certificate"
  PAYCLAIMSCANCELMONTHLYINDICATOR: "pay_claims_cancel_monthly"
  PAYEECODE: "pay_code"
  PAYEENAME: "payee"
  PAYEETYPE: "cast(null as varchar)"
  PAYMENTDETAILSDESCRIPTION: "payment_details"
  PAYMENT_MODE: "payment_mode"
  PAYMENTPLAN: "payment_plan"
  PAYMENTSCHEDULE: "payment_schedule"
  REWARD_SCHEME_APPLICABLE_INDICATOR: "applicable_for_reward"
  SERVICETAXAPPLICABLEINDICATOR: "service_tax"
  TDSCERTIFICATEISSUEDATE: "cast(null as timestamp_ntz)"
  TDSCERTIFICATENUMBER: "cast(null as varchar)"
  TDSCERTIFICATETYPE: "cast(null as varchar)"
  TDS_CODE: "tds_code"
  TDS_CODE_DESCRIPTION: "tds_code_desc"
  TDSDETAILDESCRIPTION: "tds_details"
  TDSSECTIONCODE: "cast(null as varchar)"
  EMPLOYEERELATIONSHIPDETAIL: "relationship_with_employee"
  EXISTINGCUSTOMERINDICATOR: "are_you_an_existing_bajaj_allianz_customer"
  GROUPCOMPANYRELATIONSHIPDECLARATION: "provide_a_declaration_to_confirm_that_the_service_provider_relationship_with_any_bajaj_group"
  HNIRELATIONSHIPDETAIL: "relationship_with_hni"
  PRIVERELATIONSHIPDETAIL: "relationship_with_prive"
  REFERENCECODE: "reference_code"
  REFERENCENAME: "reference"
  RELATEDTOINSURERGROUPINDICATOR: "any_relation_with_bajaj_group"
  RELATIONSHIPOWNERMANAGERNAME: "name_of_the_zonal_or_national_manager"
  TRANSACTSWITHOTHEROFFICEINDICATOR: "transacts_business_with_other_bagic_office_also"
  UNIONTERRITORYINDICATOR: "ut_flag"
  CATEGORYVALUE: "category_value"
  HNIFLAG: "hni_flag"
  PRIVEFLAG: "prive_flag"
  PROFILECODE: "profile"
  CONTACT_PERSON_NAME: "contact_person_name"
  CONTACTVERIFICATIONREQUIREDINDICATOR: "number_validation_required"
  WEBSITEURL: "webaddress"
  NOMINEEDETAIL: "nominee_detail"
  RELATEDPARTYRELATIONSHIPTYPE: "relationship"
  RELATIONSHIPOTHERDETAIL: "other_relationship"
  EMPLOYERDETAILS: "employers_details"
  INSURANCEINDUSTRYEXPERIENCEINDICATOR: "whether_you_have_worked_with_insurance_or_not"
  INSUREDOCCUPATIONDETAIL: "insured_occupation_details"
  INVESTIGATIONFIELDEXPERIENCEYEARS: "total_working_experience_in_investigation_field"
  OVERALLEXPERIENCEDESCRIPTION: "overall_experience"
  SKILLSETDESCRIPTION: "skills"
  TOTALWORKEXPERIENCEYEARS: "no_of_years_of_work_experience"
  TOTAL_YEARS_OF_EXPERIENCE: "years_of_experience"
  DISABILITY_BODY_LOCATION: "location_of_disability"
  BRANCHMANAGERUSERIDENTIFIER: "bm_username"
  DISTRIBUTIONCLASSIFICATION: "distribution"
  DISTRIBUTORCODE: "dstr"
  RELATIONSHIP_ASSOCIATE_EMPLOYEE_CODE: "ra_ecode"
  SELLINGDEALERREFERENCE: "selling_dealer"
  SERVICINGAGENTREFERENCE: "servicing_agent"
  TECHNICALSECTIONCODE: "technical_section"
  TRANSFERCASEINDICATOR: "transfer_case"
  TRANSFER_INDICATOR: "transfer"
  ZONECODE: "zone"
  CKYCDETAILS: "claim_ckyc_details"
  CKYCNUMBERHELDINDICATOR: "do_you_have_ckyc_number"
  HOSPITALDOCUMENTSAVAILABLEINDICATOR: "view_hospital_docs"
  KYCDETAIL: "kyc_details"
  KYCRELATEDDETAIL: "kyc_related_details"
  OPTIONAL_PROOF_OF_POSSESSION_TYPE: "pop_optional"
  PANAADHAARLINKED: "pan_aadhaar_linked"
  PANAPPLIEDINDICATOR: "pan_applied_for"
  PANAPPNO: "pan_application_no"
  PRIMARY_PROOF_OF_POSSESSION_TYPE: "pop_primary"
  PROOFOFADDRESSSTATUS: "poa_status"
  PROOFOFIDENTITYSTATUS: "poi_status"
  REQUIREDDOCUMENTSSUBMITTEDINDICATOR: "submission_of_required_documents"
  SERVICETAXCERTIFICATESUBMITTEDINDICATOR: "service_tax_copy"
  ALTERNATELOCATIONDETAILS: "alternate_location_details"
  BUSINESS_DESCRIPTION: "business_details"
  BUSINESSSECTORCODE: "sector_selection"
  CLIENTGEOGRAPHY: "client_geography"
  COORDINATINGOFFICEADDRESS: "address_of_the_coordinating_office"
  CREDITLIMITCINNUMBER: "credit_limit_cin_no"
  DEDICATEDSTAFFCOUNTFORINSURER: "staff_strength_for_bagic"
  DEDICATEDTEAMLEADERCOUNTFORINSURER: "team_leader_for_bagic"
  GOVERNMENTBODYTYPE: "type_of_government"
  INFRASTRUCTURE_SUB_SECTOR: "infrastructure_subsector"
  OTHERRELATEDENTITIES: "other_entities"
  OWNERSHIPTYPE: "ownership"
  REGISTERED_BUSINESS_TRUST_INDICATOR: "is_the_organisation_a_registered_business_trust"
  REGISTERED_COMPANY_INDICATOR: "are_you_registered_company"
  REPRESENTED_BUSINESS_NAME: "business_company"
  TOTALTEAMLEADERCOUNT: "team_leader_total"
  TOTALTEAMSTRENGTH: "total_team_strength"
  YEAROFESTABLISHMENT: "year_of_establishment_of_contractors_firm"
  ADVANCEAMOUNT: "advance_amount"
  ADVANCEPAYMENTAPPLICABLEINDICATOR: "advance_payment_applicable"
  ADVANCEPAYMENTENDDATE: "(advance_payment_end_date)::timestamp_ntz"
  ADVANCEPAYMENTSTARTDATE: "(advance_payment_start_date)::timestamp_ntz"
  BANKACCOUNTDETAILTEXT: "provider_bank_details"
  CHARGEFILEREFERENCE: "charge_file_details"
  CREDITCARDACCEPTEDINDICATOR: "credit_card_accepted"
  CREDITLIMITAMOUNT: "credit_limit"
  CREDITTERMSDETAIL: "credit_details"
  DEDUCTCLAIMSINDICATOR: "deduct_claims_flag"
  ZEROCHARGEBACKPROGRAMMEENROLLEDINDICATOR: "enrolled_in_zero_chargeback_pgrm"
  DELAYEDSUBMISSIONDISCOUNTAPPLICABLEINDICATOR: "delayed_submission_discount_applicable"
  DISCOUNTANDLOADINGTERMS: "discount_and_loading"
  DISCOUNTTYPE: "discount_type"
  FLATRATEBASISINDICATOR: "flat_rate_basis"
  HOSPITALSPECIFICBILLITEMCODE: "hospital_speciific_item_codes_in_bill"
  NEGOTIATIONENDDATE: "(hospital_tariff_under_negotiation_end_date)::timestamp_ntz"
  NEGOTIATIONREMARKS: "hospital_tariff_under_negotiation_remarks"
  NEGOTIATIONSTARTDATE: "(hospital_tariff_under_negotiation_start_date)::timestamp_ntz"
  PACKAGEACCEPTANCEDATE: "(package_acceptance_date)::timestamp_ntz"
  PACKAGETYPE: "package_type"
  STEPDOWNAPPLICABLEINDICATOR: "step_down_applicable"
  SURCHARGEPERCENTAGE: "surcharge"
  TARIFFDOCUMENTREFERENCE: "hospital_tariff_docs"
  TARIFFDOCUMENTSAVAILABLEINDICATOR: "view_tariff_docs"
  TARIFFLINEREMARKS: "step_down_option_for_room_rent_remarks"
  TARIFFMASTERUPLOADEDINDICATOR: "tariff_master_upload"
  TARIFFSTANDARDISEDINDICATOR: "tariff_standardization"
  ASSESSMENTERRORDESCRIPTION: "error_committed_during_assessment"
  ASSESSMENTREPORTQUALITYSCORE: "quality_of_assessment_report"
  AVERAGE_ADMISSION_TIME: "average_admission_time"
  AVERAGE_DISCHARGE_TIME: "average_discharge_time"
  AVERAGELENGTHOFSTAYMEDICALCASES: "average_length_of_stay_for_medical_cases"
  AVERAGELENGTHOFSTAYSURGICALCASES: "average_length_of_stay_for_surgical_cases"
  BED_OCCUPANCY_RATE: "bed_occupancy_rate_in_hospital"
  CERTIFICATIONNUMBER: "certification_no"
  CERTIFICATIONTYPE: "certification"
  CITYSCORE: "score_of_city"
  CSECTIONRATE: "c_section_rate"
  DISCOUNTSCORE: "score_of_discount"
  DISCREPANCYNOTED: "discrepancy"
  EMPANELMENTRECOMMENDATION: "recommendation"
  EVALUATIONLOGINFORMATION: "evaluation_log_information"
  EVALUATIONRECOMMENDATION: "final_rating_and_recommendation"
  EVALUATIONREPORTREFERENCE: "evaluation_report"
  ILMREVIEWFEEDBACK: "ilm_feedback"
  ILMREVIEWREMARKS: "ilm_remarks"
  MEDICALRECORDSCODINGPROCEDURE: "coding_procedure_followed_by_medical_records_department"
  MONTHLYCASEVOLUMEOTHERINDUSTRYDEDICATED: "volume_of_cases_from_other_industry_monthlyfor_bagic"
  MONTHLYCASEVOLUMEOTHERINDUSTRYTOTAL: "volume_of_cases_from_other_industry_monthly_total"
  MONTHLYCASEVOLUMEOTHERINSURERDEDICATED: "volume_of_cases_from_other_insurance_company_monthlyfor_bagic"
  MONTHLYCASEVOLUMEOTHERINSURERTOTAL: "volume_of_cases_from_other_insurance_company_monthlytotal"
  PROACTIVEDECISIONMAKINGSCORE: "proactive_approach_in_decision_making"
  PROVIDERGRADE: "hospital_grade"
  PROVIDERQUALIFIER: "hospital_qualifier"
  QRSEVALUATIONDATE: "(qrs_date)::timestamp_ntz"
  QRSSTATUS: "qrs_status"
  QRSTYPE: "qrs_type"
  QUALITYCHECKSTAFFCOUNTDEDICATED: "quality_check_for_bagic"
  QUALITYCHECKSTAFFCOUNTTOTAL: "quality_check_total"
  REGIONALCOORDINATORREMARK: "rc_regional_coordinators_remark"
  REGULARMEDICALAUDITINDICATOR: "medical_audit_on_regular_basis"
  REPAIRERCONDUCTFEEDBACK: "feed_back_from_repairer_behavior"
  SITEVISITCONDUCTEDBY: "hospital_visited_by"
  SITEVISITCONDUCTEDINDICATOR: "hospital_visited"
  SITEVISITDATE: "(hospital_visit_date)::timestamp_ntz"
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS_PARTNER_BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                     source_model=metadata_dict['source_model'],
                     hashed_columns=metadata_dict['hashed_columns'],
                     derived_columns=metadata_dict['derived_columns']) }}
