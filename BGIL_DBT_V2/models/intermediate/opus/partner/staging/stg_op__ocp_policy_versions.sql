-- Staging model for source table OCP_POLICY_VERSIONS (Partner LOB; common Opus table), feeds HUB_FINANCIAL_TRANSACTION (key movement_batch_id).
-- Casting: TEXT/VARCHAR2/CHAR -> trimmed VARCHAR, NUMBER -> NUMBER, TIMESTAMP/DATE -> TIMESTAMP_NTZ.
-- Key columns (hub-key components) -> canonical trimmed VARCHAR regardless of native type,
-- for stable hashing -- same convention as the Health LOB build.
-- Columns: GG_DWHSTAGE column list (DWH_OPUS_columns_list_3185_tables.xlsx) plus INC_JOB_UPDATED_AT.
-- Reads partner_raw (prod mirror), like stg_op__ocp_policy_bases: no UTILS test copy is known for this table.
with source as (
    select
    nullif(trim("CONTRACT_ID"::varchar), '') as contract_id,
    "VERSION_NO"::number as version_no,
    "PRODUCT_ID"::number as product_id,
    "PROD_VERSION"::number as prod_version,
    nullif(trim("TOP_INDICATOR"::varchar), '') as top_indicator,
    nullif(trim("EDI_ROUTE_INFO"::varchar), '') as edi_route_info,
    "PREVIOUS_VERSION"::number as previous_version,
    "REVERSING_VERSION"::number as reversing_version,
    nullif(trim("USERNAME"::varchar), '') as username,
    "USER_PARTNER_ID"::number as user_partner_id,
    "ADJUSTMENT_COMMISSION"::number as adjustment_commission,
    nullif(trim("ADJUSTMENT_COMMISSION_SWF"::varchar), '') as adjustment_commission_swf,
    "BUSINESS_START_DATE"::timestamp_ntz as business_start_date,
    "BUSINESS_END_DATE"::timestamp_ntz as business_end_date,
    nullif(trim("OVERRIDE_INDICATOR"::varchar), '') as override_indicator,
    "PRO_RATION_FACTOR"::number as pro_ration_factor,
    nullif(trim("MOVE_CODE"::varchar), '') as move_code,
    nullif(trim("MOVEMENT_REASON_CODE"::varchar), '') as movement_reason_code,
    nullif(trim("MOVEMENT_REASON_TEXT"::varchar), '') as movement_reason_text,
    nullif(trim("CHANGE_DESCRIPTION"::varchar), '') as change_description,
    "FULL_TERM_PREMIUM"::number as full_term_premium,
    nullif(trim("FULL_TERM_PREMIUM_SWF"::varchar), '') as full_term_premium_swf,
    "ADJUSTMENT_PREMIUM"::number as adjustment_premium,
    nullif(trim("ADJUSTMENT_PREMIUM_SWF"::varchar), '') as adjustment_premium_swf,
    "UNEARNED_PREMIUM_IN"::number as unearned_premium_in,
    nullif(trim("UNEARNED_PREMIUM_IN_SWF"::varchar), '') as unearned_premium_in_swf,
    "UNEARNED_PREMIUM_OUT"::number as unearned_premium_out,
    nullif(trim("UNEARNED_PREMIUM_OUT_SWF"::varchar), '') as unearned_premium_out_swf,
    "SYSTEM_START_DATE"::timestamp_ntz as system_start_date,
    "SYSTEM_END_DATE"::timestamp_ntz as system_end_date,
    nullif(trim("INTERNAL_EXTERNAL_INDICATOR"::varchar), '') as internal_external_indicator,
    nullif(trim("SUB_MOVEMENT_TYPE"::varchar), '') as sub_movement_type,
    nullif(trim("MANUAL_REINS_COINS_INDICATOR"::varchar), '') as manual_reins_coins_indicator,
    nullif(trim("CONTRACT_STATUS"::varchar), '') as contract_status,
    "REGRESS_BATCH_ID"::number as regress_batch_id,
    nullif(trim("MOVEMENT_BATCH_ID"::varchar), '') as movement_batch_id,
    nullif(trim("EXT_USER"::varchar), '') as ext_user,
    "GG_CHANGE_DATE"::timestamp_ntz as gg_change_date,
    "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('partner_raw', 'OCP_POLICY_VERSIONS') }}
)
select * from source
