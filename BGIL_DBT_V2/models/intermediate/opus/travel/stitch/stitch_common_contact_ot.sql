{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_CONTACT (Opus Travel), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (EMAIL_ADDRESS, LANDLINE_NUMBER, MOBILE_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_ot__common_contact, the single source_model of sat_common_contact_opus_trv.
with
t0_raw as (
    select
        intermediary as parent_bk,
        to_variant(nullif(trim(to_varchar(agentemailid)), '')) as email_address__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_TRV_LOADER_DATA' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_data') }}
),
t0 as (
    select parent_bk, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t1_raw as (
    select
        premiumpayerid as parent_bk,
        to_variant(nullif(trim(to_varchar(email)), '')) as email_address__v,
        nullif(trim(to_varchar(fax)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(mobilenumber)), '')) as mobile_number__v,
        to_variant(nullif(trim(to_varchar(telephone)), '')) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_TRV_LOADER_DATA' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_data') }}
),
t1 as (
    select parent_bk, fax_number, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number) desc) = 1
),
t2_raw as (
    select
        premiumpayerid as parent_bk,
        to_variant(nullif(trim(to_varchar(email)), '')) as email_address__v,
        nullif(trim(to_varchar(fax)), '') as fax_number,
        to_variant(nullif(trim(to_varchar(mobilenumber)), '')) as mobile_number__v,
        to_variant(nullif(trim(to_varchar(telephone)), '')) as landline_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_TRV_LOADER_LOG_TABLE' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_log_table') }}
),
t2 as (
    select parent_bk, fax_number, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(fax_number) desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
    union
    select parent_bk from t2
),
v_email_address_rows as (
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t0_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t1_raw
    where parent_bk is not null and email_address__v is not null
    union all
    select parent_bk, ktag, to_variant(email_address__v) as v, ldts from t2_raw
    where parent_bk is not null and email_address__v is not null
),
v_email_address as (
    select parent_bk, object_agg(ktag, v) as email_address
    from (
        select * from v_email_address_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_landline_number_rows as (
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t1_raw
    where parent_bk is not null and landline_number__v is not null
    union all
    select parent_bk, ktag, to_variant(landline_number__v) as v, ldts from t2_raw
    where parent_bk is not null and landline_number__v is not null
),
v_landline_number as (
    select parent_bk, object_agg(ktag, v) as landline_number
    from (
        select * from v_landline_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_mobile_number_rows as (
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t1_raw
    where parent_bk is not null and mobile_number__v is not null
    union all
    select parent_bk, ktag, to_variant(mobile_number__v) as v, ldts from t2_raw
    where parent_bk is not null and mobile_number__v is not null
),
v_mobile_number as (
    select parent_bk, object_agg(ktag, v) as mobile_number
    from (
        select * from v_mobile_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    coalesce(t1.fax_number, t2.fax_number) as fax_number,
    v_email_address.email_address::variant as email_address,
    v_landline_number.landline_number::variant as landline_number,
    v_mobile_number.mobile_number::variant as mobile_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BJAZ_TRV_LOADER_DATA' end,
        case when t1.parent_bk is not null then 'BJAZ_TRV_LOADER_DATA' end,
        case when t2.parent_bk is not null then 'BJAZ_TRV_LOADER_LOG_TABLE' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join v_email_address on v_email_address.parent_bk = ak.parent_bk
left join v_landline_number on v_landline_number.parent_bk = ak.parent_bk
left join v_mobile_number on v_mobile_number.parent_bk = ak.parent_bk
