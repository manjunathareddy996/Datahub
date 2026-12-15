{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_IDENTIFICATION (Opus Travel), PARTY grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (AADHAAR_NUMBER, GSTIN, PASSPORT_NUMBER): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_ot__party_identification, the single source_model of sat_party_identification_opus_trv.
with
t0_raw as (
    select
        payer_part_id as parent_bk,
        to_variant(nullif(trim(to_varchar(passport_no)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BA_TRV_DATA_POLICY_DTLS' as ktag
    from {{ ref('stg_ot__ba_trv_data_policy_dtls') }}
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
        to_variant(nullif(trim(to_varchar(adharcardno)), '')) as aadhaar_number__v,
        nullif(trim(to_varchar(eiano)), '') as eia_number,
        to_variant(nullif(trim(to_varchar(gstin_uin)), '')) as gstin__v,
        to_variant(nullif(trim(to_varchar(passportno)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_TRV_LOADER_DATA' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_data') }}
),
t1 as (
    select parent_bk, eia_number, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(eia_number) desc) = 1
),
t2_raw as (
    select
        premiumpayerid as parent_bk,
        to_variant(nullif(trim(to_varchar(passportno)), '')) as passport_number__v,
        INC_JOB_UPDATED_AT as ldts,
        'BJAZ_TRV_LOADER_LOG_TABLE' as ktag
    from {{ ref('stg_ot__bjaz_trv_loader_log_table') }}
),
t2 as (
    select parent_bk, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
    union
    select parent_bk from t2
),
v_aadhaar_number_rows as (
    select parent_bk, ktag, to_variant(aadhaar_number__v) as v, ldts from t1_raw
    where parent_bk is not null and aadhaar_number__v is not null
),
v_aadhaar_number as (
    select parent_bk, object_agg(ktag, v) as aadhaar_number
    from (
        select * from v_aadhaar_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_gstin_rows as (
    select parent_bk, ktag, to_variant(gstin__v) as v, ldts from t1_raw
    where parent_bk is not null and gstin__v is not null
),
v_gstin as (
    select parent_bk, object_agg(ktag, v) as gstin
    from (
        select * from v_gstin_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
),
v_passport_number_rows as (
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t0_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t1_raw
    where parent_bk is not null and passport_number__v is not null
    union all
    select parent_bk, ktag, to_variant(passport_number__v) as v, ldts from t2_raw
    where parent_bk is not null and passport_number__v is not null
),
v_passport_number as (
    select parent_bk, object_agg(ktag, v) as passport_number
    from (
        select * from v_passport_number_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    t1.eia_number as eia_number,
    v_aadhaar_number.aadhaar_number::variant as aadhaar_number,
    v_gstin.gstin::variant as gstin,
    v_passport_number.passport_number::variant as passport_number,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'BA_TRV_DATA_POLICY_DTLS' end,
        case when t1.parent_bk is not null then 'BJAZ_TRV_LOADER_DATA' end,
        case when t2.parent_bk is not null then 'BJAZ_TRV_LOADER_LOG_TABLE' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join v_aadhaar_number on v_aadhaar_number.parent_bk = ak.parent_bk
left join v_gstin on v_gstin.parent_bk = ak.parent_bk
left join v_passport_number on v_passport_number.parent_bk = ak.parent_bk
