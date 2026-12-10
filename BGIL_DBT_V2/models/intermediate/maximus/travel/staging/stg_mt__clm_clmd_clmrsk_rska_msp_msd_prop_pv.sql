{{ config(materialized='view') }}

-- Layer-1 cast for Maximus Travel source view
--   NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW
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
    nullif(trim(to_varchar("INC_JOB_CREATED_AT")), '')::timestamp_ntz as inc_job_created_at,
    "REC_REFRESH_AT"::timestamp_ntz as rec_refresh_at,
    nullif(trim(to_varchar("ACTUAL_ADMISSIBLE_AMOUNT_IN_INR")), '') as actual_admissible_amount_in_inr,
    nullif(trim(to_varchar("ACTUAL_BILL_AMOUNT")), '') as actual_bill_amount,
    nullif(trim(to_varchar("ACTUAL_BILL_CURRENCY")), '') as actual_bill_currency,
    cast(null as varchar) as address, -- DROPPED FROM SOURCE (ADDRESS): still referenced downstream, see impact report
    nullif(trim(to_varchar("AGA_DISCOUNT_REPRICING")), '') as aga_discount_repricing,
    nullif(trim(to_varchar("AMOUNT_OF_EXPENSE")), '') as amount_of_expense,
    to_timestamp(nullif(trim(to_varchar("APPLICABLE_DATE_OF_CONVERSION")), ''), 'DD/MM/YYYY') as applicable_date_of_conversion,
    nullif(trim(to_varchar("APPROVED_AMOUNT")), '') as approved_amount,
    cast(null as varchar) as approved_by, -- DROPPED FROM SOURCE (APPROVED_BY): still referenced downstream, see impact report
    cast(null as varchar) as approver, -- DROPPED FROM SOURCE (APPROVER): still referenced downstream, see impact report
    cast(null as varchar) as approvereject, -- DROPPED FROM SOURCE (APPROVEREJECT): still referenced downstream, see impact report
    cast(null as varchar) as approver_remarks, -- DROPPED FROM SOURCE (APPROVER_REMARKS): still referenced downstream, see impact report
    cast(null as varchar) as award_amount, -- DROPPED FROM SOURCE (AWARD_AMOUNT): still referenced downstream, see impact report
    nullif(trim(to_varchar("BILL_AMOUNT")), '') as bill_amount,
    nullif(trim(to_varchar("BILL_BREAKUP")), '') as bill_breakup,
    nullif(trim(to_varchar("BILL_NO")), '') as bill_no,
    nullif(trim(to_varchar("BILL_PAYABLE_REASON")), '') as bill_payable_reason,
    nullif(trim(to_varchar("BILL_STATUS")), '') as bill_status,
    nullif(trim(to_varchar("BSI")), '') as bsi,
    cast(null as varchar) as cgst, -- DROPPED FROM SOURCE (CGST): still referenced downstream, see impact report
    cast(null as varchar) as cgst_percentage, -- DROPPED FROM SOURCE (CGST_PERCENTAGE): still referenced downstream, see impact report
    cast(null as varchar) as claimant_party_code, -- DROPPED FROM SOURCE (CLAIMANT_PARTY_CODE): still referenced downstream, see impact report
    cast(null as varchar) as claimant_stake_code, -- DROPPED FROM SOURCE (CLAIMANT_STAKE_CODE): still referenced downstream, see impact report
    nullif(trim(to_varchar("COINSURANCE_EXPENSE_AMOUNT")), '') as coinsurance_expense_amount,
    nullif(trim(to_varchar("CONFIRM_PAYMENT")), '') as confirm_payment,
    nullif(trim(to_varchar("CONVERSION_RATE_IN_INR")), '') as conversion_rate_in_inr,
    nullif(trim(to_varchar("CONVERSION_RATE_TO_POLICY_SI_CURRENCY")), '') as conversion_rate_to_policy_si_currency,
    nullif(trim(to_varchar("COUNTRY_OF_LOSS")), '') as country_of_loss,
    cast(null as varchar) as current_status, -- DROPPED FROM SOURCE (CURRENT_STATUS): still referenced downstream, see impact report
    nullif(trim(to_varchar("DEDUCTION_IN_SI_CURRENCY")), '') as deduction_in_si_currency,
    cast(null as varchar) as defense_classification, -- DROPPED FROM SOURCE (DEFENSE_CLASSIFICATION): still referenced downstream, see impact report
    cast(null as varchar) as defense_status, -- DROPPED FROM SOURCE (DEFENSE_STATUS): still referenced downstream, see impact report
    cast(null as varchar) as defense_trigger_type, -- DROPPED FROM SOURCE (DEFENSE_TRIGGER_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as defense_type, -- DROPPED FROM SOURCE (DEFENSE_TYPE): still referenced downstream, see impact report
    nullif(trim(to_varchar("DISALLOWANCE_REASON")), '') as disallowance_reason,
    nullif(trim(to_varchar("DISALLOWED_AMOUNT")), '') as disallowed_amount,
    nullif(trim(to_varchar("DISALLOWED_BREAKUP")), '') as disallowed_breakup,
    nullif(trim(to_varchar("DISCOUNT")), '') as discount,
    nullif(trim(to_varchar("DISEASE_CATEGORY")), '') as disease_category,
    nullif(trim(to_varchar("EXPENSE_AMOUNT")), '') as expense_amount,
    cast(null as varchar) as expense_fee_heads, -- DROPPED FROM SOURCE (EXPENSE_FEE_HEADS): still referenced downstream, see impact report
    cast(null as varchar) as expense_fee_head_code, -- DROPPED FROM SOURCE (EXPENSE_FEE_HEAD_CODE): still referenced downstream, see impact report
    cast(null as varchar) as expense_payee_party_code, -- DROPPED FROM SOURCE (EXPENSE_PAYEE_PARTY_CODE): still referenced downstream, see impact report
    cast(null as varchar) as expense_payment_amount, -- DROPPED FROM SOURCE (EXPENSE_PAYMENT_AMOUNT): still referenced downstream, see impact report
    cast(null as varchar) as expense_payment_approved_by, -- DROPPED FROM SOURCE (EXPENSE_PAYMENT_APPROVED_BY): still referenced downstream, see impact report
    cast(null as timestamp_ntz) as expense_payment_date, -- DROPPED FROM SOURCE (EXPENSE_PAYMENT_DATE): still referenced downstream, see impact report
    cast(null as varchar) as expense_payment_reference_no, -- DROPPED FROM SOURCE (EXPENSE_PAYMENT_REFERENCE_NO): still referenced downstream, see impact report
    cast(null as varchar) as expense_payment_type, -- DROPPED FROM SOURCE (EXPENSE_PAYMENT_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as expense_portal_payment_reference_number, -- DROPPED FROM SOURCE (EXPENSE_PORTAL_PAYMENT_REFERENCE_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as expense_reference_text, -- DROPPED FROM SOURCE (EXPENSE_REFERENCE_TEXT): still referenced downstream, see impact report
    nullif(trim(to_varchar("FACILITY_NAME")), '') as facility_name,
    cast(null as varchar) as fdr_favoring, -- DROPPED FROM SOURCE (FDR_FAVORING): still referenced downstream, see impact report
    cast(null as varchar) as fdr_period, -- DROPPED FROM SOURCE (FDR_PERIOD): still referenced downstream, see impact report
    nullif(trim(to_varchar("FINAL_ADMISSIBLE_AMOUNT_IN_BILL_CURRENCY")), '') as final_admissible_amount_in_bill_currency,
    nullif(trim(to_varchar("FINAL_ADMISSIBLE_AMOUNT_IN_POLICY_SI_CURRENCY")), '') as final_admissible_amount_in_policy_si_currency,
    cast(null as varchar) as fraud_approver, -- DROPPED FROM SOURCE (FRAUD_APPROVER): still referenced downstream, see impact report
    cast(null as varchar) as fraud_approver_remarks, -- DROPPED FROM SOURCE (FRAUD_APPROVER_REMARKS): still referenced downstream, see impact report
    cast(null as varchar) as fraud_classification, -- DROPPED FROM SOURCE (FRAUD_CLASSIFICATION): still referenced downstream, see impact report
    cast(null as varchar) as fraud_requested_by, -- DROPPED FROM SOURCE (FRAUD_REQUESTED_BY): still referenced downstream, see impact report
    cast(null as varchar) as fraud_trigger_type, -- DROPPED FROM SOURCE (FRAUD_TRIGGER_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as fraud_type, -- DROPPED FROM SOURCE (FRAUD_TYPE): still referenced downstream, see impact report
    cast(null as varchar) as gst_applicability, -- DROPPED FROM SOURCE (GST_APPLICABILITY): still referenced downstream, see impact report
    cast(null as varchar) as guardian_name, -- DROPPED FROM SOURCE (GUARDIAN_NAME): still referenced downstream, see impact report
    nullif(trim(to_varchar("ICD_CODE")), '') as icd_code,
    nullif(trim(to_varchar("ICD_DESCRIPTION")), '') as icd_description,
    cast(null as varchar) as igst, -- DROPPED FROM SOURCE (IGST): still referenced downstream, see impact report
    cast(null as varchar) as igst_percentage, -- DROPPED FROM SOURCE (IGST_PERCENTAGE): still referenced downstream, see impact report
    cast(null as varchar) as interest_amount, -- DROPPED FROM SOURCE (INTEREST_AMOUNT): still referenced downstream, see impact report
    nullif(trim(to_varchar("INVOICE_NUMBER")), '') as invoice_number,
    cast(null as varchar) as is_interest_applicable, -- DROPPED FROM SOURCE (IS_INTEREST_APPLICABLE): still referenced downstream, see impact report
    nullif(trim(to_varchar("LOSS_REASON")), '') as loss_reason,
    cast(null as varchar) as mode_of_expense_payment, -- DROPPED FROM SOURCE (MODE_OF_EXPENSE_PAYMENT): still referenced downstream, see impact report
    nullif(trim(to_varchar("NON_ADMISSIBLE_AMOUNT")), '') as non_admissible_amount,
    nullif(trim(to_varchar("NON_ADMISSIBLE_REMARKS")), '') as non_admissible_remarks,
    cast(null as varchar) as no_payment_release_flag, -- DROPPED FROM SOURCE (NO_PAYMENT_RELEASE_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as no_payment_release_reason, -- DROPPED FROM SOURCE (NO_PAYMENT_RELEASE_REASON): still referenced downstream, see impact report
    cast(null as varchar) as pan_no, -- DROPPED FROM SOURCE (PAN_NO): still referenced downstream, see impact report
    nullif(trim(to_varchar("PARTICULAR")), '') as particular,
    nullif(trim(to_varchar("PARTY_NAME")), '') as party_name,
    nullif(trim(to_varchar("PARTY_NAME_CODE")), '') as party_name_code,
    nullif(trim(to_varchar("PARTY_NAME_STAKE")), '') as party_name_stake,
    nullif(trim(to_varchar("PAYEE_CODE")), '') as payee_code,
    nullif(trim(to_varchar("PAYEE_FUNCTION")), '') as payee_function,
    cast(null as varchar) as payment_date, -- DROPPED FROM SOURCE (PAYMENT_DATE): still referenced downstream, see impact report
    nullif(trim(to_varchar("PAYMENT_ID")), '') as payment_id,
    nullif(trim(to_varchar("PAYMENT_MODE")), '') as payment_mode,
    cast(null as varchar) as payment_reference_no, -- DROPPED FROM SOURCE (PAYMENT_REFERENCE_NO): still referenced downstream, see impact report
    nullif(trim(to_varchar("PAYMENT_STATUS")), '') as payment_status,
    cast(null as varchar) as payment_type_interimfinal, -- DROPPED FROM SOURCE (PAYMENT_TYPE_INTERIMFINAL): still referenced downstream, see impact report
    cast(null as varchar) as portal_payment_reference_number, -- DROPPED FROM SOURCE (PORTAL_PAYMENT_REFERENCE_NUMBER): still referenced downstream, see impact report
    nullif(trim(to_varchar("RECOVERY_AMOUNT")), '') as recovery_amount,
    cast(null as varchar) as reference_text, -- DROPPED FROM SOURCE (REFERENCE_TEXT): still referenced downstream, see impact report
    nullif(trim(to_varchar("REMARKS")), '') as remarks,
    cast(null as varchar) as requested_by, -- DROPPED FROM SOURCE (REQUESTED_BY): still referenced downstream, see impact report
    cast(null as varchar) as requestor_remarks, -- DROPPED FROM SOURCE (REQUESTOR_REMARKS): still referenced downstream, see impact report
    cast(null as varchar) as reviewed_value, -- DROPPED FROM SOURCE (REVIEWED_VALUE): still referenced downstream, see impact report
    cast(null as varchar) as review_description, -- DROPPED FROM SOURCE (REVIEW_DESCRIPTION): still referenced downstream, see impact report
    cast(null as varchar) as severity_of_defense, -- DROPPED FROM SOURCE (SEVERITY_OF_DEFENSE): still referenced downstream, see impact report
    cast(null as varchar) as severity_of_fraud, -- DROPPED FROM SOURCE (SEVERITY_OF_FRAUD): still referenced downstream, see impact report
    cast(null as varchar) as sgst, -- DROPPED FROM SOURCE (SGST): still referenced downstream, see impact report
    cast(null as varchar) as sgst_percentage, -- DROPPED FROM SOURCE (SGST_PERCENTAGE): still referenced downstream, see impact report
    cast(null as varchar) as tds_amount, -- DROPPED FROM SOURCE (TDS_AMOUNT): still referenced downstream, see impact report
    cast(null as varchar) as tds_applicability, -- DROPPED FROM SOURCE (TDS_APPLICABILITY): still referenced downstream, see impact report
    cast(null as varchar) as tds_applicable_flag, -- DROPPED FROM SOURCE (TDS_APPLICABLE_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as tds_certificate, -- DROPPED FROM SOURCE (TDS_CERTIFICATE): still referenced downstream, see impact report
    cast(null as varchar) as tds_claimant_party_code, -- DROPPED FROM SOURCE (TDS_CLAIMANT_PARTY_CODE): still referenced downstream, see impact report
    cast(null as varchar) as tds_dd_payable_at, -- DROPPED FROM SOURCE (TDS_DD_PAYABLE_AT): still referenced downstream, see impact report
    cast(null as varchar) as tds_dd_state, -- DROPPED FROM SOURCE (TDS_DD_STATE): still referenced downstream, see impact report
    cast(null as varchar) as tds_maximus_reference_no, -- DROPPED FROM SOURCE (TDS_MAXIMUS_REFERENCE_NO): still referenced downstream, see impact report
    cast(null as varchar) as tds_mode_of_payment, -- DROPPED FROM SOURCE (TDS_MODE_OF_PAYMENT): still referenced downstream, see impact report
    cast(null as varchar) as tds_nondeduction_flag, -- DROPPED FROM SOURCE (TDS_NONDEDUCTION_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as tds_nondeduction_reason, -- DROPPED FROM SOURCE (TDS_NONDEDUCTION_REASON): still referenced downstream, see impact report
    cast(null as varchar) as tds_pan_number, -- DROPPED FROM SOURCE (TDS_PAN_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as tds_portal_payment_reference_number, -- DROPPED FROM SOURCE (TDS_PORTAL_PAYMENT_REFERENCE_NUMBER): still referenced downstream, see impact report
    cast(null as varchar) as tds_rate, -- DROPPED FROM SOURCE (TDS_RATE): still referenced downstream, see impact report
    cast(null as varchar) as tds_separate_cheque_flag, -- DROPPED FROM SOURCE (TDS_SEPARATE_CHEQUE_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as tds_separate_payment_flag, -- DROPPED FROM SOURCE (TDS_SEPARATE_PAYMENT_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as tds_waived_flag, -- DROPPED FROM SOURCE (TDS_WAIVED_FLAG): still referenced downstream, see impact report
    cast(null as varchar) as tds_waived_reason, -- DROPPED FROM SOURCE (TDS_WAIVED_REASON): still referenced downstream, see impact report
    to_timestamp(nullif(trim(to_varchar("TERM_END_DATE")), ''), 'DD/MM/YYYY') as term_end_date,
    to_timestamp(nullif(trim(to_varchar("TERM_START_DATE")), ''), 'DD/MM/YYYY') as term_start_date,
    cast(null as varchar) as total_gst_percentage, -- DROPPED FROM SOURCE (TOTAL_GST_PERCENTAGE): still referenced downstream, see impact report
    nullif(trim(to_varchar("TOTAL_SI_AMOUNT_IN_POLICY_SI_CURRENCY")), '') as total_si_amount_in_policy_si_currency,
    nullif(trim(to_varchar("TOTAL_SI_POLICY_CURRENCY")), '') as total_si_policy_currency,
    nullif(trim(to_varchar("TPA_FEE")), '') as tpa_fee,
    nullif(trim(to_varchar("TPA_FEE_CURRENCY")), '') as tpa_fee_currency,
    nullif(trim(to_varchar("TYPE_OF_EXPENSES")), '') as type_of_expenses,
    nullif(trim(to_varchar("TYPE_OF_LOSS")), '') as type_of_loss,
    nullif(trim(to_varchar("TYPE_OF_PAYMENT")), '') as type_of_payment,
    nullif(trim(to_varchar("TYPE_OF_RECOVERY")), '') as type_of_recovery,
    cast(null as varchar) as ugst, -- DROPPED FROM SOURCE (UGST): still referenced downstream, see impact report
    cast(null as varchar) as ugst_percentage -- DROPPED FROM SOURCE (UGST_PERCENTAGE): still referenced downstream, see impact report
    from {{ source('maximus_travel_raw', 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW') }}

)

select * from source
