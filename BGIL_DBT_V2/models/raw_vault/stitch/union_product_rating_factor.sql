{{ config(materialized='view') }}
-- FEED for the merged SAT_PRODUCT_RATING_FACTOR (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- (ACTIVE_SEQUENCE_NUMBER). Replaces the old satfeeds / per-source unions of the four LOBs.
--       OPUS    = stg2_ot__product_rating_factor__bjaz_trv_rate_master, stg2_ot__product_rating_factor__bjaz_trv_rate_master_2, stg2_ot__product_rating_factor__bjaz_trv_rate_master_3, stg2_ot__product_rating_factor__bjaz_trv_rate_master_4
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * PRODUCT_SYSTEM_HKEY = hash(PRODUCT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     PRODUCT_HKEY is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped.
with unioned as (
    select
        PRODUCT_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        VALUE_RANGE_FROM,
        VALUE_RANGE_TO,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__product_rating_factor__bjaz_trv_rate_master') }}
    where PRODUCT_HKEY is not null
    union all
    select
        PRODUCT_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        VALUE_RANGE_FROM,
        VALUE_RANGE_TO,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__product_rating_factor__bjaz_trv_rate_master_2') }}
    where PRODUCT_HKEY is not null
    union all
    select
        PRODUCT_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        VALUE_RANGE_FROM,
        VALUE_RANGE_TO,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__product_rating_factor__bjaz_trv_rate_master_3') }}
    where PRODUCT_HKEY is not null
    union all
    select
        PRODUCT_HKEY,
        'OPUS' as SOURCE_SYSTEM,
        ACTIVE_SEQUENCE_NUMBER,
        VALUE_RANGE_FROM,
        VALUE_RANGE_TO,
        HASHDIFF,
        LOAD_DATETIME
    from {{ ref('stg2_ot__product_rating_factor__bjaz_trv_rate_master_4') }}
    where PRODUCT_HKEY is not null
)
select
    {{ automate_dv.hash(columns=['PRODUCT_HKEY', 'SOURCE_SYSTEM'], alias='PRODUCT_SYSTEM_HKEY') }},
    PRODUCT_HKEY,
    SOURCE_SYSTEM,
    ACTIVE_SEQUENCE_NUMBER,
    VALUE_RANGE_FROM,
    VALUE_RANGE_TO,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by PRODUCT_HKEY, SOURCE_SYSTEM, ACTIVE_SEQUENCE_NUMBER
    order by LOAD_DATETIME desc
) = 1
