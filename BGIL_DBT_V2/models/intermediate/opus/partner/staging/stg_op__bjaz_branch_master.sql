-- Staging model for source table BJAZ_BRANCH_MASTER (Partner LOB; common Opus table), feeds HUB_ORG_UNIT (key branch_code).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- Columns: GG_DWHSTAGE column list (DWH_OPUS_columns_list_3185_tables.xlsx) plus INC_JOB_UPDATED_AT.
-- Reads partner_raw (prod mirror), like stg_op__ocp_policy_bases: no UTILS test copy is known for this table.
-- The old opus_health_dv_dbt build staged the same columns (stg_health__bjaz_branch_master, all varchar).
with source as (
    select
    nullif(trim("BRANCH_CODE"::varchar), '') as branch_code,
    nullif(trim("BRANCH_NAME"::varchar), '') as branch_name,
    nullif(trim("BRANCH_TYPE"::varchar), '') as branch_type,
    nullif(trim("ADD_LINE1"::varchar), '') as add_line1,
    nullif(trim("ADD_LINE2"::varchar), '') as add_line2,
    nullif(trim("ADD_LINE3"::varchar), '') as add_line3,
    nullif(trim("ADD_LINE4"::varchar), '') as add_line4,
    nullif(trim("CITY"::varchar), '') as city,
    "PINCODE"::number as pincode,
    nullif(trim("TELEPHONE1"::varchar), '') as telephone1,
    nullif(trim("TELEPHONE2"::varchar), '') as telephone2,
    nullif(trim("FAX"::varchar), '') as fax,
    nullif(trim("EMAIL"::varchar), '') as email,
    nullif(trim("ACCOUNT_CATEGORY_CODE"::varchar), '') as account_category_code,
    nullif(trim("REGISTER_FLAG"::varchar), '') as register_flag,
    nullif(trim("ITC_EMAIL_ID"::varchar), '') as itc_email_id,
    "NEAREST_DM_BRANCH"::number as nearest_dm_branch,
    "PARENT_BRANCH_CODE"::number as parent_branch_code,
    nullif(trim("STATE"::varchar), '') as state,
    nullif(trim("REN_TELEPHONE1"::varchar), '') as ren_telephone1,
    "RECORD_DATE"::timestamp_ntz as record_date,
    nullif(trim("ACT_INACT_STATUS"::varchar), '') as act_inact_status,
    nullif(trim("ADD_REMARKS"::varchar), '') as add_remarks,
    nullif(trim("REASON_FOR_ACT_DEACT"::varchar), '') as reason_for_act_deact,
    nullif(trim("BM_USERNAME"::varchar), '') as bm_username,
    nullif(trim("PRINT_ZONE"::varchar), '') as print_zone,
    nullif(trim("STATE_CODE"::varchar), '') as state_code,
    nullif(trim("UT_FLAG"::varchar), '') as ut_flag,
    nullif(trim("BAGIC_GSTN"::varchar), '') as bagic_gstn,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'BJAZ_BRANCH_MASTER') }}
)
select * from source
