-- Staging model for source table OCP_POLICY_BASES (Partner LOB).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- All rows are kept here; the TOP_INDICATOR = 'Y' filter for HUB_POLICY is applied in stg2.
with source as (
    select
    nullif(trim("CONTRACT_ID"::varchar), '') as contract_id,
    "VERSION_NO"::number as version_no,
    nullif(trim("ACTION_CODE"::varchar), '') as action_code,
    nullif(trim("TOP_INDICATOR"::varchar), '') as top_indicator,
    "GROUP_ID"::number as group_id,
    nullif(trim("OTHER_COMPANY_REFERENCE"::varchar), '') as other_company_reference,
    "PRODUCER_ROLE"::number as producer_role,
    nullif(trim("TAX_STATUS"::varchar), '') as tax_status,
    "COMPANY_ID"::number as company_id,
    nullif(trim("POLICY_REF"::varchar), '') as policy_ref,
    "PREVIOUS_VERSION"::number as previous_version,
    "REVERSING_VERSION"::number as reversing_version,
    nullif(trim("ACCOUNT_NO"::varchar), '') as account_no,
    nullif(trim("GEOGRAPHIC_SCOPE"::varchar), '') as geographic_scope,
    nullif(trim("BOOKING_FREQUENCY"::varchar), '') as booking_frequency,
    nullif(trim("MANUAL_REINS_IND"::varchar), '') as manual_reins_ind,
    "TERM_START_DATE"::timestamp_ntz as term_start_date,
    "TERM_END_DATE"::timestamp_ntz as term_end_date,
    nullif(trim("BILL_TYPE_METHOD_OF_PAYMENT"::varchar), '') as bill_type_method_of_payment,
    nullif(trim("COINSURANCE_LEAD_FOLLOWER"::varchar), '') as coinsurance_lead_follower,
    nullif(trim("MANUAL_COINS_IND"::varchar), '') as manual_coins_ind,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    nullif(trim("OP"::varchar), '') as op,
    "COMPANY_ORG_UNIT"::number as company_org_unit,
    "AGENT_ROLE"::number as agent_role,
    nullif(trim("FREQUENCY_PAYMENT_PLAN"::varchar), '') as frequency_payment_plan,
    nullif(trim("COMPANY_FUND"::varchar), '') as company_fund,
    "DMS_COMMIT_TIMESTAMP"::timestamp_ntz as dms_commit_timestamp,
    "DMS_TIMESTAMP"::timestamp_ntz as dms_timestamp,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'OCP_POLICY_BASES') }}
)
select * from source
