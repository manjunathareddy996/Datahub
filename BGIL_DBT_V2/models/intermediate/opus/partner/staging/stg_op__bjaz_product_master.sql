-- Staging model for source table BJAZ_PRODUCT_MASTER (Partner LOB; common Opus table), feeds HUB_PRODUCT (key product_4digit_code).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- Columns: GG_DWHSTAGE column list (DWH_OPUS_columns_list_3185_tables.xlsx) plus INC_JOB_UPDATED_AT.
-- Reads partner_raw (prod mirror), like stg_op__ocp_policy_bases: no UTILS test copy is known for this table.
with source as (
    select
    "DEPARTMENT_CODE"::number as department_code,
    nullif(trim("PRODUCT_CODE"::varchar), '') as product_code,
    "OPUS_PRODUCT_ID"::number as opus_product_id,
    nullif(trim("PRODUCT_NAME"::varchar), '') as product_name,
    "TARIFF_YN"::number as tariff_yn,
    nullif(trim("PRODUCT_4DIGIT_CODE"::varchar), '') as product_4digit_code,
    nullif(trim("CC_DISPLAYED_YN"::varchar), '') as cc_displayed_yn,
    nullif(trim("WEB_DISPLAYED_YN"::varchar), '') as web_displayed_yn,
    nullif(trim("RI_YN"::varchar), '') as ri_yn,
    nullif(trim("MST_YN"::varchar), '') as mst_yn,
    nullif(trim("COVERNOTE_CODES"::varchar), '') as covernote_codes,
    nullif(trim("LOSS_RATIO_YN"::varchar), '') as loss_ratio_yn,
    nullif(trim("RI_DEPT_SUBCODE"::varchar), '') as ri_dept_subcode,
    "RI_DEPT_CODE"::number as ri_dept_code,
    nullif(trim("UIN_NO"::varchar), '') as uin_no,
    "PRODUCT_FILE_DATE"::timestamp_ntz as product_file_date,
    "PRODUCT_EXP_DATE"::timestamp_ntz as product_exp_date,
    nullif(trim("POLICY_SCH_PROD_NAME"::varchar), '') as policy_sch_prod_name,
    nullif(trim("GIOS_LOAN_VAL"::varchar), '') as gios_loan_val,
    nullif(trim("RETAIL_UIN"::varchar), '') as retail_uin,
    nullif(trim("COMMERCIAL_UIN"::varchar), '') as commercial_uin,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'BJAZ_PRODUCT_MASTER') }}
)
select * from source
