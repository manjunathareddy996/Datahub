{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_TRAVEL_OT (Opus Travel), RISK_OBJECT grain (one row per traveller).
-- Plain SQL: no custom macro, no watermark. Same logic as the old opus_travel_dv_dbt build:
--   * old stitch_risk_person_travel_trip_attrs: BJAZ_TRV_LOADER_DATA and BA_TRV_DATA_POLICY_DTLS joined on POLICY_REF
--     (policy grain, latest row per policy_ref);
--   * old stg2_risk_person_travel_bjaz_trv_loader_data_member1..5: each policy fanned out to its 5 travellers,
--     key = policy_ref || '|MEMBERn' (the HUB_RISK_OBJECT legs stg2_ot_hub__bjaz_trv_loader_data__risk_object_member1..5);
--     policy-level trip values go to every traveller; GEOGRAPHICAL_ZONE / TRIP_DURATION coalesce the loader value first,
--     then the BA_TRV_DATA_POLICY_DTLS value;
--   * old stg2_aug_risk_person_travel_bjaz_trv_loader_data_member1..5 (merged augmented sat): ALTITUDE_LIMIT and
--     MODE_OF_TRANSPORT on every traveller;
--   * old stg2_risk_person_travel_bjaz_trv_loader_log_table: own row keyed on POLICYNUMBER
--     (HUB_RISK_OBJECT leg stg2_ot_hub__bjaz_trv_loader_log_table__risk_object).
-- Traveller rows are driven by BJAZ_TRV_LOADER_DATA only (the table the member hub legs read), so every traveller key
-- has a hub row. A POLICY_REF found only in BA_TRV_DATA_POLICY_DTLS has no traveller in the hub and is not emitted.
-- No row is keyed on the bare POLICY_REF: the hub has no such key (those rows were the orphans).
-- Trip dates are parsed to timestamp_ntz (parse_ts) to match the Maximus feed of the merged sat.
-- record_source = source TABLE NAME(S) of the sources that have a row; load_datetime = max of their ldts.
-- Output feeds stg2_ot__risk_person_travel, the single source_model of sat_risk_person_travel_opus_trv.
with
loader as (
    select *
    from {{ ref('stg_ot__bjaz_trv_loader_data') }}
    where policy_ref is not null
    qualify row_number() over (partition by policy_ref order by inc_job_updated_at desc,
        hash(member1passportno, member2passportno, member3passportno, member4passportno, member5passportno,
             noofjourneydays, returndate, departuredate, prjourney, areaplan, altitude, modeoftransport) desc) = 1
),
dtls as (
    select *
    from {{ ref('stg_ot__ba_trv_data_policy_dtls') }}
    where policy_ref is not null
    qualify row_number() over (partition by policy_ref order by inc_job_updated_at desc,
        hash(no_of_days, type_of_visa, destination, travel_area_plan_no, travel_area_plan_nm) desc) = 1
),
log_tbl as (
    select *
    from {{ ref('stg_ot__bjaz_trv_loader_log_table') }}
    where policynumber is not null
    qualify row_number() over (partition by policynumber order by INC_JOB_UPDATED_AT desc,
        hash(destination, pareaplan) desc) = 1
),
travellers as (
    {%- for n in range(1, 6) %}
    select
        l.policy_ref || '|MEMBER{{ n }}' as parent_bk,
        nullif(trim(to_varchar(l.member{{ n }}passportno)), '') as passport_number,
        coalesce(nullif(trim(to_varchar(l.noofjourneydays)), ''), nullif(trim(to_varchar(d.no_of_days)), '')) as trip_duration,
        {{ parse_ts('l.returndate') }} as trip_end_date,
        {{ parse_ts('l.departuredate') }} as trip_start_date,
        nullif(trim(to_varchar(l.prjourney)), '') as trip_type,
        nullif(trim(to_varchar(d.type_of_visa)), '') as visa_type,
        nullif(trim(to_varchar(d.destination)), '') as destination_country,
        coalesce(nullif(trim(to_varchar(l.areaplan)), ''), nullif(trim(to_varchar(d.travel_area_plan_no)), ''), nullif(trim(to_varchar(d.travel_area_plan_nm)), '')) as geographical_zone,
        nullif(trim(to_varchar(l.altitude)), '') as altitude_limit,
        nullif(trim(to_varchar(l.modeoftransport)), '') as mode_of_transport,
        iff(d.policy_ref is not null, 'BJAZ_TRV_LOADER_DATA, BA_TRV_DATA_POLICY_DTLS', 'BJAZ_TRV_LOADER_DATA') as record_source,
        greatest_ignore_nulls(l.inc_job_updated_at, d.inc_job_updated_at) as load_datetime
    from loader l
    left join dtls d on d.policy_ref = l.policy_ref
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
log_rows as (
    select
        policynumber as parent_bk,
        cast(null as varchar) as passport_number,
        cast(null as varchar) as trip_duration,
        cast(null as timestamp_ntz) as trip_end_date,
        cast(null as timestamp_ntz) as trip_start_date,
        cast(null as varchar) as trip_type,
        cast(null as varchar) as visa_type,
        nullif(trim(to_varchar(destination)), '') as destination_country,
        nullif(trim(to_varchar(pareaplan)), '') as geographical_zone,
        cast(null as varchar) as altitude_limit,
        cast(null as varchar) as mode_of_transport,
        'BJAZ_TRV_LOADER_LOG_TABLE' as record_source,
        INC_JOB_UPDATED_AT as load_datetime
    from log_tbl
)
select * from travellers
union all
select * from log_rows
