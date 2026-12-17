-- Staging model for source table BJAZ_MOT_COVER_EXTN (Opus Motor LOB), feeds HUB_COVERAGE.
-- Ported from BGIL_DBT/opus_motor_dv_dbt stg_motor__bjaz_mot_cover_extn; only the model prefix changed
-- (stg_motor__ -> stg_om__). Source motor_test_raw = BAGIC_PREPROD_CURATED_DB.UTILS, the YTD copy made by
-- opus_motor_dv_dbt/analyses/motor_test_raw_ytd_copy.sql, as in the old build.
-- Every column is trimmed varchar, as in the old build (no source data types were available there).
-- All rows are kept here; the TOP_INDICATOR = 'Y' filter for HUB_COVERAGE is applied in stg2.
with source as (

    select
        nullif(trim(to_varchar("ACTION_CODE")), '') as action_code,
        nullif(trim(to_varchar("VERSION_NO")), '') as version_no,
        nullif(trim(to_varchar("OBJECT_ID")), '') as object_id,
        nullif(trim(to_varchar("TOP_INDICATOR")), '') as top_indicator,
        nullif(trim(to_varchar("PREVIOUS_VERSION")), '') as previous_version,
        nullif(trim(to_varchar("REVERSING_VERSION")), '') as reversing_version,
        nullif(trim(to_varchar("CONTRACT_ID")), '') as contract_id,
        nullif(trim(to_varchar("PARTITION_NO")), '') as partition_no,
        nullif(trim(to_varchar("COVER_CODE")), '') as cover_code,
        nullif(trim(to_varchar("COVER_NO")), '') as cover_no,
        nullif(trim(to_varchar("COVER_RATE")), '') as cover_rate,
        nullif(trim(to_varchar("VOLUNTARY_EXCESS")), '') as voluntary_excess,
        nullif(trim(to_varchar("PA_NO_OF_PERSONS")), '') as pa_no_of_persons,
        nullif(trim(to_varchar("PA_NO_DRV_CL")), '') as pa_no_drv_cl,
        nullif(trim(to_varchar("COVER_DISC")), '') as cover_disc,
        nullif(trim(to_varchar("COVER_LOAD")), '') as cover_load,
        nullif(trim(to_varchar("ENABLE_DISC")), '') as enable_disc,
        nullif(trim(to_varchar("TYRE1")), '') as tyre1,
        nullif(trim(to_varchar("TYRE2")), '') as tyre2,
        nullif(trim(to_varchar("TYRE3")), '') as tyre3,
        nullif(trim(to_varchar("TYRE4")), '') as tyre4,
        nullif(trim(to_varchar("TYRE5")), '') as tyre5,
        nullif(trim(to_varchar("LAIDUP_TYPE")), '') as laidup_type,
        nullif(trim(to_varchar("LAIDUP_SUBTYPE")), '') as laidup_subtype,
        nullif(trim(to_varchar("LAIDUP_START_DT")), '') as laidup_start_dt,
        nullif(trim(to_varchar("LAIDUP_END_DT")), '') as laidup_end_dt,
        nullif(trim(to_varchar("GG_CHANGE_DATE")), '') as gg_change_date,
        "INC_JOB_UPDATED_AT"::timestamp_ntz as inc_job_updated_at
    from {{ source('motor_test_raw', 'BJAZ_MOT_COVER_EXTN') }}

)

select * from source
