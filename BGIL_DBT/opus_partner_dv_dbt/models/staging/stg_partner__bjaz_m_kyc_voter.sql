{{ config(materialized='view') }}

-- Staging model for source table BJAZ_M_KYC_VOTER (Partner + KYC scope).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, DATE/TIMESTAMP ->
-- TIMESTAMP_NTZ. Key columns (hub-key components) -> canonical trimmed VARCHAR
-- regardless of native type, for stable hashing -- the baseline's own convention.

with source as (

    select
    "VOTER_ID"::number as voter_id,
    nullif(trim("VOTER_NUMBER"::varchar), '') as voter_number,
    upper(nullif(trim("NAME"::varchar), '')) as name,
    upper(nullif(trim("RELATIVE_NAME"::varchar), '')) as relative_name,
    nullif(trim("AGE"::varchar), '') as age,
    nullif(trim("GENDER"::varchar), '') as gender,
    upper(nullif(trim("PART_NAME"::varchar), '')) as part_name,
    upper(nullif(trim("DISTRICT"::varchar), '')) as district,
    upper(nullif(trim("STATE"::varchar), '')) as state,
    nullif(trim("LAST_UPDATE"::varchar), '') as last_update,
    nullif(trim("STATUS"::varchar), '') as status,
    nullif(trim("AUTH_STATUS"::varchar), '') as auth_status,
    to_timestamp_ntz(nullif(regexp_replace("EXPIRY_DATE"::varchar, '^Z[ ]*', ''), '')) as expiry_date,
    "AUTH_ID"::number as auth_id,
    to_timestamp_ntz(nullif(regexp_replace("CREATED_DATE"::varchar, '^Z[ ]*', ''), '')) as created_date,
    to_timestamp_ntz(nullif(regexp_replace("MODIFY_DATE"::varchar, '^Z[ ]*', ''), '')) as modify_date,
    to_timestamp_ntz(nullif(regexp_replace("GG_CHANGE_DATE"::varchar, '^Z[ ]*', ''), '')) as gg_change_date,
    to_timestamp_ntz(regexp_replace("INC_JOB_UPDATED_AT"::varchar, '^Z[ ]*', '')) as inc_job_updated_at
    from {{ source(var('partner_source', 'partner_test_raw'), 'BJAZ_M_KYC_VOTER') }}

)

select * from source
