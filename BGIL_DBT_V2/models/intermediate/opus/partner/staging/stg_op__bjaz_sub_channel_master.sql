-- Staging model for source table BJAZ_SUB_CHANNEL_MASTER (Partner LOB; common Opus table), feeds HUB_DISTRIBUTION_CHANNEL (key org_sub_channel_code).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- Columns: GG_DWHSTAGE column list (DWH_OPUS_columns_list_3185_tables.xlsx) plus INC_JOB_UPDATED_AT.
-- Reads partner_raw (prod mirror), like stg_op__ocp_policy_bases: no UTILS test copy is known for this table.
-- Requested as BJAZ_SUBCHANNEL_MASTER; the OPUS table name is BJAZ_SUB_CHANNEL_MASTER.
with source as (
    select
    "SR_NO"::number as sr_no,
    nullif(trim("ORG_CHANNEL_CODE"::varchar), '') as org_channel_code,
    nullif(trim("ORG_SUB_CHANNEL_CODE"::varchar), '') as org_sub_channel_code,
    nullif(trim("ORG_SUB_CHANNEL_NAME"::varchar), '') as org_sub_channel_name,
    nullif(trim("FIN_SUB_CHANNEL_CODE"::varchar), '') as fin_sub_channel_code,
    nullif(trim("DESCRIPTION"::varchar), '') as description,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'BJAZ_SUB_CHANNEL_MASTER') }}
)
select * from source
