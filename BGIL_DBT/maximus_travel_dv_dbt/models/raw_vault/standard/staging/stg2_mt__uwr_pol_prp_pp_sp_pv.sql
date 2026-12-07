{{ config(materialized='view') }}

-- WIDE stage() for Maximus Travel view
--   NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW
-- Covers this view's 15 key slot(s) and its 20 1:1 satellite target(s) in one pass,
-- with a separately-named hashdiff per satellite so each is scoped to its own payload.
-- The bare HASHDIFF the sibling contract requires is produced by the satfeed layer,
-- which is the only place one name can serve one satellite (BD7).
--
-- Fan-in families on this view, if any, are handled by the unpivot layer instead: one
-- row per instance cannot be expressed as columns of one row here.
--
-- Every BK is the guarded rendering. When every non-literal operand is blank the key is
-- NULL, the hub feed drops it, and audit_mt_key_rejections counts the drop per hub per
-- feeder -- so a zero is a measured zero (directive D-REJECT).
--
--   DISTRIBUTION_CHANNEL_HKEY          HUB_DISTRIBUTION_CHANNEL  (1 row(s) in the map)
--   DISTRIBUTION_CHANNEL_HKEY__V2      HUB_DISTRIBUTION_CHANNEL  (5 row(s) in the map)
--   LOCATION_HKEY__CORRESPONDENCE_LOCAL HUB_LOCATION / correspondence-local  (9 row(s) in the map)
--   LOCATION_HKEY__PERMANENT_OVERSEAS  HUB_LOCATION / permanent-overseas  (7 row(s) in the map)
--   LOCATION_HKEY__PROPOSER_CORRESPONDENCE_LOCAL HUB_LOCATION / proposer@correspondence-local  (1 row(s) in the map)
--   LOCATION_HKEY__PROPOSER_PERMANENT_OVERSEAS HUB_LOCATION / proposer@permanent-overseas  (1 row(s) in the map)
--   ORG_UNIT_HKEY__SERVICING_BRANCH    HUB_ORG_UNIT / servicing-branch  (1 row(s) in the map)
--   PARTY_HKEY__BAGIC_EMPLOYEE         HUB_PARTY / bagic-employee  (2 row(s) in the map)
--   PARTY_HKEY__PARENT_PARTY           HUB_PARTY / parent-party  (1 row(s) in the map)
--   PARTY_HKEY__PROPOSER               HUB_PARTY / proposer  (129 row(s) in the map)
--   PARTY_HKEY__PROPOSER_CORRESPONDENCE_LOCAL HUB_PARTY / proposer@correspondence-local  (1 row(s) in the map)
--   PARTY_HKEY__PROPOSER_PERMANENT_OVERSEAS HUB_PARTY / proposer@permanent-overseas  (1 row(s) in the map)
--   PARTY_LOCATION_HKEY__PROPOSER_CORRESPONDENCE_LOCAL LNK_PARTY_LOCATION / proposer@correspondence-local  LINK
--   PARTY_LOCATION_HKEY__PROPOSER_PERMANENT_OVERSEAS LNK_PARTY_LOCATION / proposer@permanent-overseas  LINK
--   PARTY_ROLE_HKEY__PROPOSER          LNK_PARTY_ROLE / proposer  LINK
--   HASHDIFF_CHANNEL_DEFINITION        SAT_CHANNEL_DEFINITION payload 4 of 5 live here
--   HASHDIFF_COMMON_ADDRESS            SAT_COMMON_ADDRESS payload 9 of 16 live here
--   HASHDIFF_COMMON_CLASSIFICATION     SAT_COMMON_CLASSIFICATION payload 2 of 4 live here
--   HASHDIFF_COMMON_COMMUNICATION_PREFERENCE SAT_COMMON_COMMUNICATION_PREFERENCE payload 3 of 4 live here
--   HASHDIFF_COMMON_CONSENT            SAT_COMMON_CONSENT payload 1 of 2 live here
--   HASHDIFF_LNK_ROLE_AGENT            SAT_LNK_ROLE_AGENT payload 9 of 9 live here
--   HASHDIFF_LNK_ROLE_CUSTOMER         SAT_LNK_ROLE_CUSTOMER payload 2 of 3 live here
--   HASHDIFF_LNK_ROLE_EMPLOYEE         SAT_LNK_ROLE_EMPLOYEE payload 1 of 1 live here
--   HASHDIFF_PARTY_AML_SCREENING       SAT_PARTY_AML_SCREENING payload 1 of 1 live here
--   HASHDIFF_PARTY_CONTACT_ADDRESS_LINK SAT_PARTY_CONTACT_ADDRESS_LINK payload 1 of 1 live here
--   HASHDIFF_PARTY_EMPLOYMENT          SAT_PARTY_EMPLOYMENT payload 4 of 4 live here
--   HASHDIFF_PARTY_FINANCIAL_PROFILE   SAT_PARTY_FINANCIAL_PROFILE payload 1 of 2 live here
--   HASHDIFF_PARTY_FRAUD_PROFILE       SAT_PARTY_FRAUD_PROFILE payload 4 of 4 live here
--   HASHDIFF_PARTY_HEALTH_PROFILE      SAT_PARTY_HEALTH_PROFILE payload 6 of 6 live here
--   HASHDIFF_PARTY_IDENTITY            SAT_PARTY_IDENTITY payload 10 of 15 live here
--   HASHDIFF_PARTY_INDIVIDUAL_DEMOGRAPHICS SAT_PARTY_INDIVIDUAL_DEMOGRAPHICS payload 6 of 6 live here
--   HASHDIFF_PARTY_KYC                 SAT_PARTY_KYC payload 7 of 8 live here
--   HASHDIFF_PARTY_ONBOARDING_JOURNEY  SAT_PARTY_ONBOARDING_JOURNEY payload 4 of 4 live here
--   HASHDIFF_PARTY_ORGANISATION_PROFILE SAT_PARTY_ORGANISATION_PROFILE payload 18 of 18 live here
--   HASHDIFF_PARTY_PAYOUT_PROFILE      SAT_PARTY_PAYOUT_PROFILE payload 1 of 1 live here

{%- set yaml_metadata -%}
source_model: 'resolved_mt__uwr_pol_prp_pp_sp_pv'
hashed_columns:
  DISTRIBUTION_CHANNEL_HKEY: 'DISTRIBUTION_CHANNEL_NK'
  DISTRIBUTION_CHANNEL_HKEY__V2: 'DISTRIBUTION_CHANNEL_NK__V2'
  LOCATION_HKEY__CORRESPONDENCE_LOCAL: 'LOCATION_NK__CORRESPONDENCE_LOCAL'
  LOCATION_HKEY__PERMANENT_OVERSEAS: 'LOCATION_NK__PERMANENT_OVERSEAS'
  LOCATION_HKEY__PROPOSER_CORRESPONDENCE_LOCAL: 'LOCATION_NK__PROPOSER_CORRESPONDENCE_LOCAL'
  LOCATION_HKEY__PROPOSER_PERMANENT_OVERSEAS: 'LOCATION_NK__PROPOSER_PERMANENT_OVERSEAS'
  ORG_UNIT_HKEY__SERVICING_BRANCH: 'ORG_UNIT_NK__SERVICING_BRANCH'
  PARTY_HKEY__BAGIC_EMPLOYEE: 'PARTY_NK__BAGIC_EMPLOYEE'
  PARTY_HKEY__PARENT_PARTY: 'PARTY_NK__PARENT_PARTY'
  PARTY_HKEY__PROPOSER: 'PARTY_NK__PROPOSER'
  PARTY_HKEY__PROPOSER_CORRESPONDENCE_LOCAL: 'PARTY_NK__PROPOSER_CORRESPONDENCE_LOCAL'
  PARTY_HKEY__PROPOSER_PERMANENT_OVERSEAS: 'PARTY_NK__PROPOSER_PERMANENT_OVERSEAS'
  PARTY_LOCATION_HKEY__PROPOSER_CORRESPONDENCE_LOCAL: 'PARTY_LOCATION_NK__PROPOSER_CORRESPONDENCE_LOCAL'
  PARTY_LOCATION_HKEY__PROPOSER_PERMANENT_OVERSEAS: 'PARTY_LOCATION_NK__PROPOSER_PERMANENT_OVERSEAS'
  PARTY_ROLE_HKEY__PROPOSER: 'PARTY_ROLE_NK__PROPOSER'
  HASHDIFF_CHANNEL_DEFINITION:
    is_hashdiff: true
    columns:
      - 'CHANNEL_NAME'
      - 'CHANNEL_REMARKS'
      - 'CHANNEL_TYPE'
      - 'SUB_CHANNEL_CODE'
      - 'SUB_CHANNEL_EFFECTIVE_DATE'
  HASHDIFF_COMMON_ADDRESS:
    is_hashdiff: true
    columns:
      - 'ADDRESS_LINE_1'
      - 'ADDRESS_LINE_2'
      - 'ADDRESS_LINE_3'
      - 'ADDRESS_TYPE_CODE'
      - 'CARE_OF_NAME'
      - 'CITY'
      - 'COUNTRY_CODE'
      - 'COUNTRY_NAME'
      - 'DISTRICT'
      - 'LANDMARK'
      - 'LOCALITY'
      - 'POSTAL_CODE'
      - 'POST_OFFICE_NAME'
      - 'STATE_CODE'
      - 'STATE_NAME'
      - 'STREET_NAME'
  HASHDIFF_COMMON_CLASSIFICATION:
    is_hashdiff: true
    columns:
      - 'CATEGORY_CODE'
      - 'SEGMENT_NAME'
      - 'TIER_CODE'
      - 'VALUE_BAND'
  HASHDIFF_COMMON_COMMUNICATION_PREFERENCE:
    is_hashdiff: true
    columns:
      - 'GO_GREEN_OPT_IN_INDICATOR'
      - 'PREFERRED_CHANNEL_CODE'
      - 'PREFERRED_LANGUAGE_CODE'
      - 'SMS_OPT_IN_INDICATOR'
  HASHDIFF_COMMON_CONSENT:
    is_hashdiff: true
    columns:
      - 'CONSENT_GIVEN_INDICATOR'
      - 'DATA_SHARING_CONSENT_INDICATOR'
  HASHDIFF_LNK_ROLE_AGENT:
    is_hashdiff: true
    columns:
      - 'AGENT_CODE'
      - 'IRDAI_AGENT_LICENCE_NUMBER'
      - 'IRDA_LISTED_PRIMARY_PROFESSION'
      - 'LICENCE_CATEGORY'
      - 'LICENCE_DETAILS_DESCRIPTION'
      - 'LICENCE_EXPIRY_DATE'
      - 'LICENCE_ISSUE_DATE'
      - 'SPECIAL_TDS_RATE'
      - 'SPECIAL_TDS_RATE_APPLICABLE_INDICATOR'
  HASHDIFF_LNK_ROLE_CUSTOMER:
    is_hashdiff: true
    columns:
      - 'CONSENT_FOR_DATA_SHARING_INDICATOR'
      - 'PREFERRED_CUSTOMER_INDICATOR'
      - 'VIP_INDICATOR'
  HASHDIFF_LNK_ROLE_EMPLOYEE:
    is_hashdiff: true
    columns:
      - 'EMPLOYEE_CODE'
  HASHDIFF_PARTY_AML_SCREENING:
    is_hashdiff: true
    columns:
      - 'SCREENING_STATUS'
  HASHDIFF_PARTY_CONTACT_ADDRESS_LINK:
    is_hashdiff: true
    columns:
      - 'ADDRESS_PROOF_TYPE'
      - 'ADDRESS_USAGE_TYPE'
  HASHDIFF_PARTY_EMPLOYMENT:
    is_hashdiff: true
    columns:
      - 'EMPLOYER_NAME'
      - 'OCCUPATION_CODE'
      - 'OCCUPATION_DESCRIPTION'
      - 'PROFESSIONAL_REGISTRATION_NUMBER'
      - 'EMPLOYER_DETAILS_NARRATIVE'
      - 'PRIMARY_PROFESSION'
      - 'USED_CAR_DEALER_OCCUPATION_INDICATOR'
  HASHDIFF_PARTY_FINANCIAL_PROFILE:
    is_hashdiff: true
    columns:
      - 'CREDIT_SCORE'
      - 'INCOME_SOURCE'
      - 'BANKING_DETAILS_NARRATIVE'
      - 'CHEQUE_RECEIPTING_BLOCKED_INDICATOR'
      - 'CHEQUE_RECEIPTING_BLOCK_REASON'
      - 'CREDIT_CARD_DETAILS_NARRATIVE'
      - 'CREDIT_LIMIT_REFERENCE'
      - 'HIGH_NET_WORTH_INDIVIDUAL_INDICATOR'
      - 'INCOME_SEGMENT'
      - 'INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR'
      - 'LOWER_TDS_CERTIFICATE_REFERENCE'
      - 'MONTHLY_INCOME_DECLARED'
  HASHDIFF_PARTY_FRAUD_PROFILE:
    is_hashdiff: true
    columns:
      - 'NEGATIVE_LIST_DATE'
      - 'NEGATIVE_LIST_INDICATOR'
      - 'NEGATIVE_LIST_REASON'
      - 'NON_DISCLOSURE_ACTION_INITIATED_INDICATOR'
  HASHDIFF_PARTY_HEALTH_PROFILE:
    is_hashdiff: true
    columns:
      - 'CURRENT_MEDICATION_DETAIL'
      - 'DISABILITY_INDICATOR'
      - 'DISABILITY_PERCENTAGE'
      - 'HEIGHT'
      - 'PRE_EXISTING_DISEASE_DESCRIPTION'
      - 'WEIGHT'
      - 'DISABILITY_BODY_LOCATION'
      - 'ICD_DIAGNOSIS_CODE'
      - 'SURGERY_HISTORY_DESCRIPTION'
  HASHDIFF_PARTY_IDENTITY:
    is_hashdiff: true
    columns:
      - 'AGE'
      - 'COUNTRY_OF_BIRTH'
      - 'COUNTRY_OF_RESIDENCE'
      - 'DATE_OF_BIRTH'
      - 'FIRST_NAME'
      - 'GENDER_CODE'
      - 'LAST_NAME'
      - 'MIDDLE_NAME'
      - 'NATIONALITY'
      - 'PARTY_FULL_NAME'
      - 'PARTY_LEGAL_NAME'
      - 'PARTY_STATUS'
      - 'PARTY_SUB_TYPE_CODE'
      - 'PARTY_TYPE_CODE'
      - 'SALUTATION'
      - 'CREATED_BY_USER_REFERENCE'
      - 'GUARDIAN_NAME'
      - 'PARTY_COUNTRY'
      - 'RECORD_LAST_MODIFIED_DATE'
      - 'SOURCE_REFERENCE_CODE'
  HASHDIFF_PARTY_INDIVIDUAL_DEMOGRAPHICS:
    is_hashdiff: true
    columns:
      - 'EDUCATIONAL_QUALIFICATION'
      - 'FATHER_NAME'
      - 'HIGHEST_DEGREE'
      - 'MARITAL_STATUS'
      - 'SPOUSE_NAME'
      - 'YEARS_IN_CITY'
      - 'AGE_BAND'
      - 'BASIC_QUALIFICATION_BOARD_NAME'
      - 'BASIC_QUALIFICATION_DETAILS'
      - 'BASIC_QUALIFICATION_ROLL_NUMBER'
      - 'DATE_OF_MARRIAGE'
      - 'EDUCATIONAL_INSTITUTE_NAME'
      - 'MOTHER_MAIDEN_NAME'
      - 'NOMINEE_DETAILS_DESCRIPTION'
      - 'NUMBER_OF_DAUGHTERS'
      - 'NUMBER_OF_SONS'
      - 'OTHER_QUALIFICATION_DESCRIPTION'
      - 'OTHER_RELATIONSHIP_DESCRIPTION'
      - 'PERSONAL_DETAILS_DESCRIPTION'
      - 'PROFESSIONAL_QUALIFICATION'
      - 'QUALIFICATION_DETAILS'
      - 'QUALIFICATION_MONTH_OF_PASSING'
      - 'RELATIONSHIP_TO_PRIMARY_INSURED'
      - 'YEAR_OF_PASSING_QUALIFICATION'
  HASHDIFF_PARTY_KYC:
    is_hashdiff: true
    columns:
      - 'CKYC_DETAILS_NARRATIVE'
      - 'CKYC_NUMBER_HELD_DECLARED_INDICATOR'
      - 'CKYC_REGISTRATION_STATUS'
      - 'KYC_COMPLETION_DATE'
      - 'KYC_DETAILS_DESCRIPTION'
      - 'KYC_DETAIL_DESCRIPTION'
      - 'KYC_RELATED_DETAILS_DESCRIPTION'
      - 'KYC_STATUS'
  HASHDIFF_PARTY_ONBOARDING_JOURNEY:
    is_hashdiff: true
    columns:
      - 'EXAMINATION_REFERENCE'
      - 'ONBOARDING_START_DATE'
      - 'PREVIOUS_EMPLOYER_NAME'
      - 'PRIOR_WORK_EXPERIENCE_YEARS'
      - 'APPLICATION_REJECTION_REASON'
      - 'APPOINTMENT_CATEGORY'
      - 'APPOINTMENT_ISSUE_DATE'
      - 'CANDIDATE_BACKGROUND_SUMMARY'
      - 'IRDA_CODE_EXAMINATION_DETAILS'
      - 'PARTY_DECLARATION_TEXT'
      - 'PREVIOUS_EMPLOYER_LOCATION'
      - 'PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE'
      - 'PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE'
      - 'PREVIOUS_NON_GENERAL_INSURER_NAME'
      - 'PRIOR_FINANCIAL_SECTOR_EXPERIENCE'
      - 'REASON_FOR_LEAVING_PREVIOUS_EMPLOYER'
      - 'RESIGNATION_ACCEPTANCE_DATE'
      - 'RESIGNATION_SUBMISSION_DATE'
  HASHDIFF_PARTY_ORGANISATION_PROFILE:
    is_hashdiff: true
    columns:
      - 'ANNUAL_TURNOVER'
      - 'BUSINESS_REGISTRATION_DATE'
      - 'BUSINESS_REGISTRATION_NUMBER'
      - 'BUSINESS_TYPE_CODE'
      - 'DATE_OF_INCORPORATION'
      - 'INDUSTRY_CODE'
      - 'INFRASTRUCTURE_SUB_SECTOR'
      - 'LEGAL_CONSTITUTION_TYPE'
      - 'MSME_CATEGORY'
      - 'MSME_INDICATOR'
      - 'NATURE_OF_BUSINESS'
      - 'NIC_CODE'
      - 'OTHER_INDUSTRY_TYPE_DESCRIPTION'
      - 'PAID_UP_CAPITAL'
      - 'PARENT_ENTITY_NAME'
      - 'REGISTERED_BUSINESS_TRUST_INDICATOR'
      - 'REGISTERED_COMPANY_DECLARED_INDICATOR'
      - 'TRADE_NAME'
  HASHDIFF_PARTY_PAYOUT_PROFILE:
    is_hashdiff: true
    columns:
      - 'GST_APPLICABLE_INDICATOR'
derived_columns:
  DISTRIBUTION_CHANNEL_BK: "nullif(trim(case when nullif(trim(agent_channel),'') is not null then nullif(trim(agent_channel), '') end),'')"
  DISTRIBUTION_CHANNEL_NK: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(agent_channel),'') is not null then nullif(trim(agent_channel), '') end),''))"
  DISTRIBUTION_CHANNEL_BK__V2: "nullif(trim(case when nullif(trim(partner_ref),'') is not null then nullif(trim(partner_ref), '') end),'')"
  DISTRIBUTION_CHANNEL_NK__V2: "'HUB_DISTRIBUTION_CHANNEL|' || (nullif(trim(case when nullif(trim(partner_ref),'') is not null then nullif(trim(partner_ref), '') end),''))"
  LOCATION_BK__CORRESPONDENCE_LOCAL: "nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'')"
  LOCATION_NK__CORRESPONDENCE_LOCAL: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''))"
  LOCATION_BK__PERMANENT_OVERSEAS: "nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),'')"
  LOCATION_NK__PERMANENT_OVERSEAS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),''))"
  LOCATION_BK__PROPOSER_CORRESPONDENCE_LOCAL: "nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'')"
  LOCATION_NK__PROPOSER_CORRESPONDENCE_LOCAL: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''))"
  LOCATION_BK__PROPOSER_PERMANENT_OVERSEAS: "nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),'')"
  LOCATION_NK__PROPOSER_PERMANENT_OVERSEAS: "'HUB_LOCATION|' || (nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),''))"
  ORG_UNIT_BK__SERVICING_BRANCH: "nullif(trim(case when nullif(trim(location_code),'') is not null then nullif(trim(location_code), '') end),'')"
  ORG_UNIT_NK__SERVICING_BRANCH: "'HUB_ORG_UNIT|' || (nullif(trim(case when nullif(trim(location_code),'') is not null then nullif(trim(location_code), '') end),''))"
  PARTY_BK__BAGIC_EMPLOYEE: "nullif(trim(case when nullif(trim(bagic_employee_code),'') is not null then 'EMP:' || nullif(trim(bagic_employee_code), '') end),'')"
  PARTY_NK__BAGIC_EMPLOYEE: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(bagic_employee_code),'') is not null then 'EMP:' || nullif(trim(bagic_employee_code), '') end),''))"
  PARTY_BK__PARENT_PARTY: "nullif(trim(case when nullif(trim(parent_party_code),'') is not null then nullif(trim(parent_party_code), '') end),'')"
  PARTY_NK__PARENT_PARTY: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(parent_party_code),'') is not null then nullif(trim(parent_party_code), '') end),''))"
  PARTY_BK__PROPOSER: "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')"
  PARTY_NK__PROPOSER: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  PARTY_BK__PROPOSER_CORRESPONDENCE_LOCAL: "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')"
  PARTY_NK__PROPOSER_CORRESPONDENCE_LOCAL: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  PARTY_BK__PROPOSER_PERMANENT_OVERSEAS: "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')"
  PARTY_NK__PROPOSER_PERMANENT_OVERSEAS: "'HUB_PARTY|' || (nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''))"
  PARTY_LOCATION_BK__PROPOSER_CORRESPONDENCE_LOCAL: "coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''),'')"
  PARTY_LOCATION_NK__PROPOSER_CORRESPONDENCE_LOCAL: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),''),''))"
  PARTY_LOCATION_BK__PROPOSER_PERMANENT_OVERSEAS: "coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),''),'')"
  PARTY_LOCATION_NK__PROPOSER_PERMANENT_OVERSEAS: "'LNK_PARTY_LOCATION|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'') || '|' || coalesce(nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),''),''))"
  PARTY_ROLE_BK__PROPOSER: "coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),'')"
  PARTY_ROLE_NK__PROPOSER: "'LNK_PARTY_ROLE|' || (coalesce(nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),''),''))"
  ADDRESS_LINE_1: 'coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1)'
  ADDRESS_LINE_2: 'coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2)'
  ADDRESS_LINE_3: 'coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3)'
  ADDRESS_PROOF_TYPE: 'address_proof'
  ADDRESS_TYPE_CODE: 'cast(null as varchar)'
  ADDRESS_USAGE_TYPE: "coalesce(nullif(trim(current_permanent_overseas_address_type), ''),'')"
  AGE: 'age'
  AGENT_CODE: 'irda_code'
  ANNUAL_TURNOVER: 'annual_turnover'
  BUSINESS_REGISTRATION_NUMBER: 'company_no'
  CARE_OF_NAME: 'addressee'
  CATEGORY_CODE: 'category'
  CHANNEL_NAME: 'cast(null as varchar)'
  CHANNEL_REMARKS: 'partner_details'
  CHANNEL_TYPE: 'partner_type'
  CITY: 'coalesce(correspondence_local_address_city_town_village, current_permanent_overseas_address_city_town_village)'
  CKYC_REGISTRATION_STATUS: 'coalesce(ckyc_status, claim_ckyc_status, claim_ckyc_status_)'
  CONSENT_FOR_DATA_SHARING_INDICATOR: 'customer_consent_for_data_sharing'
  CONSENT_GIVEN_INDICATOR: 'customer_consent'
  COUNTRY_CODE: 'cast(null as varchar)'
  COUNTRY_NAME: 'coalesce(correspondence_local_address_country, current_permanent_overseas_address_country)'
  COUNTRY_OF_BIRTH: 'country_of_birth'
  COUNTRY_OF_RESIDENCE: 'country_of_residence'
  CREDIT_SCORE: 'cast(null as varchar)'
  CURRENT_MEDICATION_DETAIL: 'medicine_name'
  DATE_OF_BIRTH: 'date_of_birth'
  DATE_OF_INCORPORATION: 'date_of_registration_or_incorporation'
  DISABILITY_INDICATOR: 'physically_challenged'
  DISABILITY_PERCENTAGE: 'disability_percentage'
  DISTRICT: 'correspondence_local_address_district'
  EDUCATIONAL_QUALIFICATION: 'coalesce(education, educational_qualification)'
  EMPLOYEE_CODE: 'staff_number'
  EMPLOYER_NAME: 'employer_name'
  EXAMINATION_REFERENCE: 'exam_details'
  FATHER_NAME: 'father_name'
  FIRST_NAME: 'cast(null as varchar)'
  GENDER_CODE: 'gender'
  GO_GREEN_OPT_IN_INDICATOR: 'issue_all_policies_in_electronic_format'
  GST_APPLICABLE_INDICATOR: 'gst_payment_flag'
  HEIGHT: 'height'
  HIGHEST_DEGREE: 'highest_qualification_details'
  INCOME_SOURCE: 'income_source'
  INDUSTRY_CODE: 'coalesce(client_industry_type, industry_code)'
  IRDAI_AGENT_LICENCE_NUMBER: 'license_number'
  KYC_COMPLETION_DATE: 'kyc_timestamp'
  KYC_STATUS: 'kyc_verification'
  LANDMARK: 'cast(null as varchar)'
  LAST_NAME: 'cast(null as varchar)'
  LEGAL_CONSTITUTION_TYPE: 'constitution_of_business'
  LICENCE_CATEGORY: 'license_type'
  LICENCE_EXPIRY_DATE: 'license_expiry_date'
  LICENCE_ISSUE_DATE: 'license_issue_date'
  LOCALITY: 'cast(null as varchar)'
  MARITAL_STATUS: 'marital_status'
  MIDDLE_NAME: 'cast(null as varchar)'
  MSME_CATEGORY: 'msme_classification'
  MSME_INDICATOR: 'msme_applicable'
  NATIONALITY: 'country_of_citizenship'
  NATURE_OF_BUSINESS: 'business_details'
  NEGATIVE_LIST_INDICATOR: 'blacklisted'
  NEGATIVE_LIST_REASON: 'coalesce(blacklist_details, reason_for_blacklisting)'
  NIC_CODE: 'sector_selection'
  OCCUPATION_CODE: 'occupation_list'
  OCCUPATION_DESCRIPTION: 'occupation'
  ONBOARDING_START_DATE: 'application_date'
  PAID_UP_CAPITAL: 'paid_up_capital'
  PARENT_ENTITY_NAME: 'coalesce(global_co_name, parent_co)'
  PARTY_FULL_NAME: 'bagic_employee_name'
  PARTY_LEGAL_NAME: 'coalesce(company, legal_name_of_business)'
  PARTY_STATUS: 'cast(null as varchar)'
  PARTY_SUB_TYPE_CODE: 'type_of_insured'
  PARTY_TYPE_CODE: 'policy_holder_type'
  POSTAL_CODE: 'coalesce(current_permanent_overseas_address_pin_code, local_address_pin_code)'
  POST_OFFICE_NAME: 'cast(null as varchar)'
  PREFERRED_CHANNEL_CODE: 'preferred_mode_of_communication'
  PREFERRED_CUSTOMER_INDICATOR: 'cast(null as varchar)'
  PREFERRED_LANGUAGE_CODE: 'coalesce(communication_and_preferred_language, languages_preferred)'
  PREVIOUS_EMPLOYER_NAME: 'previous_company_name'
  PRE_EXISTING_DISEASE_DESCRIPTION: 'disease_name'
  PRIOR_WORK_EXPERIENCE_YEARS: 'no_of_years_of_work_experience'
  PROFESSIONAL_REGISTRATION_NUMBER: 'certification_no'
  SALUTATION: 'cast(null as varchar)'
  SCREENING_STATUS: 'coalesce(aml_verification_status, claim_aml_verification_status)'
  SEGMENT_NAME: 'profile'
  SMS_OPT_IN_INDICATOR: 'cast(null as varchar)'
  SPECIAL_TDS_RATE: 'special_rate'
  SPOUSE_NAME: 'spouse_name'
  STATE_CODE: 'cast(null as varchar)'
  STATE_NAME: 'coalesce(correspondence_local_address_state, current_permanent_overseas_address_state_ut)'
  STREET_NAME: 'cast(null as varchar)'
  SUB_CHANNEL_CODE: 'sub_channel'
  SUB_CHANNEL_EFFECTIVE_DATE: 'sub_channel_effective_date'
  TIER_CODE: 'cast(null as varchar)'
  VALUE_BAND: 'cast(null as varchar)'
  VIP_INDICATOR: 'prive_flag'
  WEIGHT: 'weight'
  YEARS_IN_CITY: 'number_of_years_residing_in_the_city_of_residence'
  DATA_SHARING_CONSENT_INDICATOR: 'cast(null as varchar)'
  IRDA_LISTED_PRIMARY_PROFESSION: 'irda_list_primary_profession'
  LICENCE_DETAILS_DESCRIPTION: 'license_details'
  SPECIAL_TDS_RATE_APPLICABLE_INDICATOR: 'special_rate_applicable'
  NEGATIVE_LIST_DATE: 'date_of_blacklisting'
  NON_DISCLOSURE_ACTION_INITIATED_INDICATOR: 'nondisclosure_initiated'
  CKYC_DETAILS_NARRATIVE: 'coalesce(ckyc_details, claim_ckyc_details)'
  CKYC_NUMBER_HELD_DECLARED_INDICATOR: 'do_you_have_ckyc_number'
  KYC_DETAILS_DESCRIPTION: 'cast(null as varchar)'
  KYC_DETAIL_DESCRIPTION: 'kyc_details'
  KYC_RELATED_DETAILS_DESCRIPTION: 'kyc_related_details'
  BUSINESS_REGISTRATION_DATE: 'date_of_registration'
  BUSINESS_TYPE_CODE: 'business_type'
  INFRASTRUCTURE_SUB_SECTOR: 'infrastructure_subsector'
  OTHER_INDUSTRY_TYPE_DESCRIPTION: 'other_client_industry_type'
  REGISTERED_BUSINESS_TRUST_INDICATOR: 'is_the_organisation_a_registered_business_trust'
  REGISTERED_COMPANY_DECLARED_INDICATOR: 'are_you_registered_company'
  TRADE_NAME: 'trade_name'
  EMPLOYER_DETAILS_NARRATIVE: 'employers_details'
  PRIMARY_PROFESSION: 'primary_profession'
  USED_CAR_DEALER_OCCUPATION_INDICATOR: 'used_car_dealer'
  BANKING_DETAILS_NARRATIVE: 'banking_details'
  CHEQUE_RECEIPTING_BLOCKED_INDICATOR: 'cheque_receipting_blocked'
  CHEQUE_RECEIPTING_BLOCK_REASON: 'remarks_for_cheque_receipting_blocked'
  CREDIT_CARD_DETAILS_NARRATIVE: 'credit_card_details'
  CREDIT_LIMIT_REFERENCE: 'credit_limit_cin_no'
  HIGH_NET_WORTH_INDIVIDUAL_INDICATOR: 'hni_flag'
  INCOME_SEGMENT: 'cast(null as varchar)'
  INCOME_TAX_RETURN_FILED_LAST_TWO_YEARS_INDICATOR: 'filed_it_last_2_years'
  LOWER_TDS_CERTIFICATE_REFERENCE: 'cast(null as varchar)'
  MONTHLY_INCOME_DECLARED: 'monthly_income'
  DISABILITY_BODY_LOCATION: 'location_of_disability'
  ICD_DIAGNOSIS_CODE: 'icd'
  SURGERY_HISTORY_DESCRIPTION: 'surgery_details'
  CREATED_BY_USER_REFERENCE: 'cast(null as varchar)'
  GUARDIAN_NAME: 'cast(null as varchar)'
  PARTY_COUNTRY: 'country'
  RECORD_LAST_MODIFIED_DATE: 'cast(null as varchar)'
  SOURCE_REFERENCE_CODE: 'cast(null as varchar)'
  AGE_BAND: 'cast(null as varchar)'
  BASIC_QUALIFICATION_BOARD_NAME: 'board_name_for_basic_qualification'
  BASIC_QUALIFICATION_DETAILS: 'basic_qualifications_details'
  BASIC_QUALIFICATION_ROLL_NUMBER: 'roll_no_for_basic_qualification'
  DATE_OF_MARRIAGE: 'date_of_marriage'
  EDUCATIONAL_INSTITUTE_NAME: 'institute_name'
  MOTHER_MAIDEN_NAME: 'coalesce(mothers_maiden_name, mother_maiden_name)'
  NOMINEE_DETAILS_DESCRIPTION: 'nominee_details'
  NUMBER_OF_DAUGHTERS: 'number_of_daughters'
  NUMBER_OF_SONS: 'number_of_son'
  OTHER_QUALIFICATION_DESCRIPTION: 'other_qualification'
  OTHER_RELATIONSHIP_DESCRIPTION: 'other_relationship'
  PERSONAL_DETAILS_DESCRIPTION: 'personal_details'
  PROFESSIONAL_QUALIFICATION: 'professional_qualification'
  QUALIFICATION_DETAILS: 'qualifications_details'
  QUALIFICATION_MONTH_OF_PASSING: 'month_of_passing'
  RELATIONSHIP_TO_PRIMARY_INSURED: 'relationship'
  YEAR_OF_PASSING_QUALIFICATION: 'year_of_passing'
  APPLICATION_REJECTION_REASON: 'rejected_reason'
  APPOINTMENT_CATEGORY: 'category_of_appointment'
  APPOINTMENT_ISSUE_DATE: 'date_of_issue_of_appointment'
  CANDIDATE_BACKGROUND_SUMMARY: 'background_of_candidate'
  IRDA_CODE_EXAMINATION_DETAILS: 'examinations_details_for_irda_code'
  PARTY_DECLARATION_TEXT: 'declaration'
  PREVIOUS_EMPLOYER_LOCATION: 'previous_company_location'
  PREVIOUS_EMPLOYER_PARENT_INTERMEDIARY_CODE: 'previous_company_parent_imd_code'
  PREVIOUS_EMPLOYER_PARENT_SUB_INTERMEDIARY_CODE: 'previous_company_parent_subimd_code'
  PREVIOUS_NON_GENERAL_INSURER_NAME: 'name_of_nongeneral_insurer_worked_for'
  PRIOR_FINANCIAL_SECTOR_EXPERIENCE: 'insurancebankingfinancial_experience'
  REASON_FOR_LEAVING_PREVIOUS_EMPLOYER: 'reason_for_leaving_remarks'
  RESIGNATION_ACCEPTANCE_DATE: 'date_of_acceptance_of_resignation'
  RESIGNATION_SUBMISSION_DATE: 'date_of_submitting_resignation'
  LOAD_DATETIME: 'REC_REFRESH_AT'
  RECORD_SOURCE: '!MAXIMUS_TRAVEL_NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
