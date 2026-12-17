-- Staging model for source table AGENTS (Partner LOB; common Opus table), feeds HUB_AGENT (key loginname).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- Columns: GG_DWHSTAGE column list (DWH_OPUS_columns_list_3185_tables.xlsx) plus INC_JOB_UPDATED_AT.
-- Reads partner_raw (prod mirror), like stg_op__ocp_policy_bases: no UTILS test copy is known for this table.
-- PASSWORD is left out on purpose (credential column).
with source as (
    select
    nullif(trim("AGENTCODE"::varchar), '') as agentcode,
    nullif(trim("LOGINNAME"::varchar), '') as loginname,
    nullif(trim("AGENTNAME"::varchar), '') as agentname,
    nullif(trim("LOCATIONCODE"::varchar), '') as locationcode,
    nullif(trim("STATUS"::varchar), '') as status,
    nullif(trim("CONTROL"::varchar), '') as control,
    nullif(trim("DM_YN"::varchar), '') as dm_yn,
    "EXPIRY_DATE"::timestamp_ntz as expiry_date,
    "EVENT_DATE"::timestamp_ntz as event_date,
    "EXP_COUNT"::number as exp_count,
    nullif(trim("LOGIN_STATUS"::varchar), '') as login_status,
    "LAST_LOGIN"::timestamp_ntz as last_login,
    "REF_NO"::number as ref_no,
    nullif(trim("DEALER_CD"::varchar), '') as dealer_cd,
    nullif(trim("PAY_ACCESS"::varchar), '') as pay_access,
    "LOGON_COUNT"::number as logon_count,
    "LOGON_TIME"::timestamp_ntz as logon_time,
    "LOGON_CHECK"::timestamp_ntz as logon_check,
    "MARINE_CERT_ISSUE_FLAG"::number as marine_cert_issue_flag,
    "EXT_USER_ID"::number as ext_user_id,
    "LOGIN_TIME"::timestamp_ntz as login_time,
    nullif(trim("MC_REG_FLAG"::varchar), '') as mc_reg_flag,
    nullif(trim("HC_CLAIM_REG_FLAG"::varchar), '') as hc_claim_reg_flag,
    nullif(trim("DM_USER_YN"::varchar), '') as dm_user_yn,
    nullif(trim("DM_USER_EMAIL_ID"::varchar), '') as dm_user_email_id,
    "DM_BRANCH_CODE"::number as dm_branch_code,
    nullif(trim("SUBIMD_ID"::varchar), '') as subimd_id,
    nullif(trim("SHOW_REMUNERATION"::varchar), '') as show_remuneration,
    nullif(trim("ID_TYPE"::varchar), '') as id_type,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'AGENTS') }}
)
select * from source
