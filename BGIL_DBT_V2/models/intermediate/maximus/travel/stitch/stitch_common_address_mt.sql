{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_ADDRESS (Maximus Travel), LOCATION grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns (ADDRESS): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_mt__common_address, the single source_model of sat_common_address_maxi_trv.
with
t0_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(pin_code), ''), '')), '||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(pin_code)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__clm_clmd_clma_msp_msd_prop_pv') }}
),
t0 as (
    select parent_bk, city, postal_code, state_name, ldts
    from t0_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, postal_code, state_name) desc) = 1
),
t1_raw as (
    select
        nullif(trim(case when nullif(trim(address_for_reference),'') is not null then md5(upper(regexp_replace(trim(nullif(trim(address_for_reference), '')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(landmark)), '') as landmark,
        nullif(trim(to_varchar(coalesce(area, areaclaim))), '') as locality,
        nullif(trim(to_varchar(pin_code)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(coalesce(address_for_reference, correspondence_address, select_inspection_address))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(coalesce(address_for_reference, correspondence_address, select_inspection_address))), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__clm_clmd_clmap_pv') }}
),
t1 as (
    select parent_bk, city, landmark, locality, postal_code, state_name, ldts
    from t1_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, landmark, locality, postal_code, state_name) desc) = 1
),
t2_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(pin_code), ''), '')), '||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(pin_code)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__clm_clmd_clmcov_msd_prop_pv') }}
),
t2 as (
    select parent_bk, city, postal_code, state_name, ldts
    from t2_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, postal_code, state_name) desc) = 1
),
t3_raw as (
    select
        nullif(trim(case when nullif(trim(address),'') is not null then md5(upper(regexp_replace(trim(nullif(trim(address), '')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv') }}
),
t3 as (
    select parent_bk, ldts
    from t3_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
t4_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(location),''), nullif(trim(city_name),''), nullif(trim(country_of_loss),'')) is not null then md5(upper(regexp_replace(trim(upper(nullif(trim(coalesce(nullif(trim(location), ''), '') || '|' || coalesce(nullif(trim(city_name), ''), '') || '|' || coalesce(nullif(trim(country_of_loss), ''), '')), '||'))), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city_name)), '') as city,
        nullif(trim(to_varchar(hospital_country)), '') as country_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(coalesce(hospital_address, location))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(coalesce(hospital_address, location))), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__clm_clmd_clmrsk_rska_properties_pv') }}
),
t4 as (
    select parent_bk, city, country_name, ldts
    from t4_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name) desc) = 1
),
t5_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(address),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(district), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pin_code), ''), '')), '####')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(district)), '') as district,
        nullif(trim(to_varchar(pin_code)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DISPATCH_DETAILS' as ktag
    from {{ ref('resolved_mt__uwr_pol_disp') }}
),
t5 as (
    select parent_bk, city, district, postal_code, state_name, ldts
    from t5_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, district, postal_code, state_name) desc) = 1
),
t6_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(district)), '') as district,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS' as ktag
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pa') }}
),
t6 as (
    select parent_bk, city, country_name, district, postal_code, state_name, ldts
    from t6_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, district, postal_code, state_name) desc) = 1
),
t7_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(area),''), nullif(trim(land_mark),''), nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(area), ''), '') || '#' || coalesce(nullif(trim(land_mark), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pincode), ''), '')), '####')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(land_mark)), '') as landmark,
        nullif(trim(to_varchar(area)), '') as locality,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(post_office)), '') as post_office_name,
        nullif(trim(to_varchar(state)), '') as state_name,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pa_address_prop_pv') }}
),
t7 as (
    select parent_bk, city, landmark, locality, postal_code, post_office_name, state_name, ldts
    from t7_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, landmark, locality, postal_code, post_office_name, state_name) desc) = 1
),
t8_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(addressee)), '') as care_of_name,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_city_town_village, current_permanent_overseas_address_city_town_village))), '') as city,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_country, current_permanent_overseas_address_country))), '') as country_name,
        nullif(trim(to_varchar(correspondence_local_address_district)), '') as district,
        nullif(trim(to_varchar(coalesce(current_permanent_overseas_address_pin_code, local_address_pin_code))), '') as postal_code,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_state, current_permanent_overseas_address_state_ut))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
),
t8 as (
    select parent_bk, care_of_name, city, country_name, district, postal_code, state_name, ldts
    from t8_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(care_of_name, city, country_name, district, postal_code, state_name) desc) = 1
),
t9_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(address_type)), '') as address_type_code,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(district)), '') as district,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS' as ktag
    from {{ ref('resolved_mt__uwr_pol_off_oa') }}
),
t9 as (
    select parent_bk, address_type_code, city, country_name, district, postal_code, state_name, ldts
    from t9_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(address_type_code, city, country_name, district, postal_code, state_name) desc) = 1
),
t10_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(w0_address1),''), nullif(trim(w1_address2),''), nullif(trim(w2_address3),''), nullif(trim(w3_city),''), nullif(trim(w4_state),''), nullif(trim(w5_pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(w0_address1), ''), '') || '#' || coalesce(nullif(trim(w1_address2), ''), '') || '#' || coalesce(nullif(trim(w2_address3), ''), '') || '#' || coalesce(nullif(trim(w3_city), ''), '') || '#' || coalesce(nullif(trim(w4_state), ''), '') || '#' || coalesce(nullif(trim(w5_pincode), ''), '')), '#####')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(location_type)), '') as address_type_code,
        nullif(trim(to_varchar(land_mark)), '') as landmark,
        nullif(trim(to_varchar(area)), '') as locality,
        nullif(trim(to_varchar(post_office)), '') as post_office_name,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_off_oa_address_prop_pv') }}
),
t10 as (
    select parent_bk, address_type_code, landmark, locality, post_office_name, ldts
    from t10_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(address_type_code, landmark, locality, post_office_name) desc) = 1
),
t11_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(address1),''), nullif(trim(address2),''), nullif(trim(address3),''), nullif(trim(city),''), nullif(trim(district),''), nullif(trim(state),''), nullif(trim(country),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(address1), ''), '') || '|' || coalesce(nullif(trim(address2), ''), '') || '|' || coalesce(nullif(trim(address3), ''), '') || '|' || coalesce(nullif(trim(city), ''), '') || '|' || coalesce(nullif(trim(district), ''), '') || '|' || coalesce(nullif(trim(state), ''), '') || '|' || coalesce(nullif(trim(country), ''), '') || '|' || coalesce(nullif(trim(pincode), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(country)), '') as country_name,
        nullif(trim(to_varchar(district)), '') as district,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(state)), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(address1)), ''), nullif(trim(to_varchar(address2)), ''), nullif(trim(to_varchar(address3)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS' as ktag
    from {{ ref('resolved_mt__uwr_pol_prp_pa') }}
),
t11 as (
    select parent_bk, city, country_name, district, postal_code, state_name, ldts
    from t11_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_name, district, postal_code, state_name) desc) = 1
),
t12_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(area),''), nullif(trim(land_mark),''), nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(area), ''), '') || '#' || coalesce(nullif(trim(land_mark), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pincode), ''), '')), '####')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city)), '') as city,
        nullif(trim(to_varchar(land_mark)), '') as landmark,
        nullif(trim(to_varchar(area)), '') as locality,
        nullif(trim(to_varchar(pincode)), '') as postal_code,
        nullif(trim(to_varchar(post_office)), '') as post_office_name,
        nullif(trim(to_varchar(state)), '') as state_name,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_prp_pa_address_prop_pv') }}
),
t12 as (
    select parent_bk, city, landmark, locality, postal_code, post_office_name, state_name, ldts
    from t12_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, landmark, locality, postal_code, post_office_name, state_name) desc) = 1
),
t13_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(correspondence_local_address_line_1),''), nullif(trim(correspondence_local_address_line_2),''), nullif(trim(correspondence_local_address_line_3),''), nullif(trim(correspondence_local_address_city_town_village),''), nullif(trim(correspondence_local_address_district),''), nullif(trim(correspondence_local_address_state),''), nullif(trim(correspondence_local_address_country),''), nullif(trim(local_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(correspondence_local_address_line_1), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_2), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_line_3), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_district), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_state), ''), '') || '|' || coalesce(nullif(trim(correspondence_local_address_country), ''), '') || '|' || coalesce(nullif(trim(local_address_pin_code), ''), '')), '|||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(addressee)), '') as care_of_name,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_city_town_village, current_permanent_overseas_address_city_town_village))), '') as city,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_country, current_permanent_overseas_address_country))), '') as country_name,
        nullif(trim(to_varchar(correspondence_local_address_district)), '') as district,
        nullif(trim(to_varchar(coalesce(current_permanent_overseas_address_pin_code, local_address_pin_code))), '') as postal_code,
        nullif(trim(to_varchar(coalesce(correspondence_local_address_state, current_permanent_overseas_address_state_ut))), '') as state_name,
        to_variant(iff(coalesce(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(coalesce(correspondence_local_address_line_1, current_permanent_overseas_address_line_1))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_2, current_permanent_overseas_address_line_2))), ''), nullif(trim(to_varchar(coalesce(correspondence_local_address_line_3, current_permanent_overseas_address_line_3))), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_prp_pp_sp_pv') }}
),
t13 as (
    select parent_bk, care_of_name, city, country_name, district, postal_code, state_name, ldts
    from t13_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(care_of_name, city, country_name, district, postal_code, state_name) desc) = 1
),
t14_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(addr1),''), nullif(trim(addr2),''), nullif(trim(addr3),''), nullif(trim(city_code),''), nullif(trim(state_code),''), nullif(trim(postal_code),''), nullif(trim(country_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(addr1), ''), '') || '#' || coalesce(nullif(trim(addr2), ''), '') || '#' || coalesce(nullif(trim(addr3), ''), '') || '#' || coalesce(nullif(trim(city_code), ''), '') || '#' || coalesce(nullif(trim(state_code), ''), '') || '#' || coalesce(nullif(trim(postal_code), ''), '') || '#' || coalesce(nullif(trim(country_code), ''), '')), '######')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(city_code)), '') as city,
        nullif(trim(to_varchar(country_code)), '') as country_code,
        nullif(trim(to_varchar(postal_code)), '') as postal_code,
        nullif(trim(to_varchar(state_code)), '') as state_code,
        to_variant(iff(coalesce(nullif(trim(to_varchar(addr1)), ''), nullif(trim(to_varchar(addr2)), ''), nullif(trim(to_varchar(addr3)), '')) is null, null, array_to_string(array_construct_compact(nullif(trim(to_varchar(addr1)), ''), nullif(trim(to_varchar(addr2)), ''), nullif(trim(to_varchar(addr3)), '')), ', '))) as address__v,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST' as ktag
    from {{ ref('resolved_mt__uwr_qpd_rskl') }}
),
t14 as (
    select parent_bk, city, country_code, postal_code, state_code, ldts
    from t14_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(city, country_code, postal_code, state_code) desc) = 1
),
t15_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(current_permanent_overseas_address_)), '') as full_address_text,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_ins_mbr_pp_sp_pv') }}
),
t15 as (
    select parent_bk, full_address_text, ldts
    from t15_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(full_address_text) desc) = 1
),
t16_raw as (
    select
        nullif(trim(case when coalesce(nullif(trim(current_permanent_overseas_address_line_1),''), nullif(trim(current_permanent_overseas_address_line_2),''), nullif(trim(current_permanent_overseas_address_line_3),''), nullif(trim(current_permanent_overseas_address_city_town_village),''), nullif(trim(current_permanent_overseas_address_state_ut),''), nullif(trim(current_permanent_overseas_address_country),''), nullif(trim(current_permanent_overseas_address_pin_code),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(current_permanent_overseas_address_line_1), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_2), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_line_3), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_city_town_village), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_state_ut), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_country), ''), '') || '|' || coalesce(nullif(trim(current_permanent_overseas_address_pin_code), ''), '')), '||||||')), '[[:space:]]+', ' '))) end),'') as parent_bk,
        nullif(trim(to_varchar(current_permanent_overseas_address_)), '') as full_address_text,
        REC_REFRESH_AT as ldts,
        'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' as ktag
    from {{ ref('resolved_mt__uwr_pol_prp_pp_sp_pv') }}
),
t16 as (
    select parent_bk, full_address_text, ldts
    from t16_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc, hash(full_address_text) desc) = 1
),
all_keys as (
    select parent_bk from t0
    union
    select parent_bk from t1
    union
    select parent_bk from t2
    union
    select parent_bk from t3
    union
    select parent_bk from t4
    union
    select parent_bk from t5
    union
    select parent_bk from t6
    union
    select parent_bk from t7
    union
    select parent_bk from t8
    union
    select parent_bk from t9
    union
    select parent_bk from t10
    union
    select parent_bk from t11
    union
    select parent_bk from t12
    union
    select parent_bk from t13
    union
    select parent_bk from t14
    union
    select parent_bk from t15
    union
    select parent_bk from t16
),
v_address_rows as (
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t1_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t3_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t4_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t5_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t6_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t8_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t9_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t11_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t13_raw
    where parent_bk is not null and address__v is not null
    union all
    select parent_bk, ktag, to_variant(address__v) as v, ldts from t14_raw
    where parent_bk is not null and address__v is not null
),
v_address as (
    select parent_bk, object_agg(ktag, v) as address
    from (
        select * from v_address_rows
        qualify row_number() over (partition by parent_bk, ktag order by ldts desc, hash(v) desc) = 1
    )
    group by parent_bk
)
select
    ak.parent_bk,
    coalesce(t9.address_type_code, t10.address_type_code) as address_type_code,
    coalesce(t8.care_of_name, t13.care_of_name) as care_of_name,
    coalesce(t0.city, t1.city, t2.city, t4.city, t5.city, t6.city, t7.city, t8.city, t9.city, t11.city, t12.city, t13.city, t14.city) as city,
    t14.country_code as country_code,
    coalesce(t4.country_name, t6.country_name, t8.country_name, t9.country_name, t11.country_name, t13.country_name) as country_name,
    coalesce(t5.district, t6.district, t8.district, t9.district, t11.district, t13.district) as district,
    coalesce(t1.landmark, t7.landmark, t10.landmark, t12.landmark) as landmark,
    coalesce(t1.locality, t7.locality, t10.locality, t12.locality) as locality,
    coalesce(t0.postal_code, t1.postal_code, t2.postal_code, t5.postal_code, t6.postal_code, t7.postal_code, t8.postal_code, t9.postal_code, t11.postal_code, t12.postal_code, t13.postal_code, t14.postal_code) as postal_code,
    coalesce(t7.post_office_name, t10.post_office_name, t12.post_office_name) as post_office_name,
    t14.state_code as state_code,
    coalesce(t0.state_name, t1.state_name, t2.state_name, t5.state_name, t6.state_name, t7.state_name, t8.state_name, t9.state_name, t11.state_name, t12.state_name, t13.state_name) as state_name,
    coalesce(t15.full_address_text, t16.full_address_text) as full_address_text,
    v_address.address::variant as address,
    array_to_string(array_distinct(array_construct_compact(
        case when t0.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t1.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW' end,
        case when t2.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t3.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW' end,
        case when t4.parent_bk is not null then 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW' end,
        case when t5.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DISPATCH_DETAILS' end,
        case when t6.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS' end,
        case when t7.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t8.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t9.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS' end,
        case when t10.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t11.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS' end,
        case when t12.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW' end,
        case when t13.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t14.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST' end,
        case when t15.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end,
        case when t16.parent_bk is not null then 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW' end
    )), ', ') as record_source,
    greatest_ignore_nulls(t0.ldts, t1.ldts, t2.ldts, t3.ldts, t4.ldts, t5.ldts, t6.ldts, t7.ldts, t8.ldts, t9.ldts, t10.ldts, t11.ldts, t12.ldts, t13.ldts, t14.ldts, t15.ldts, t16.ldts) as load_datetime
from all_keys ak
left join t0 on t0.parent_bk = ak.parent_bk
left join t1 on t1.parent_bk = ak.parent_bk
left join t2 on t2.parent_bk = ak.parent_bk
left join t3 on t3.parent_bk = ak.parent_bk
left join t4 on t4.parent_bk = ak.parent_bk
left join t5 on t5.parent_bk = ak.parent_bk
left join t6 on t6.parent_bk = ak.parent_bk
left join t7 on t7.parent_bk = ak.parent_bk
left join t8 on t8.parent_bk = ak.parent_bk
left join t9 on t9.parent_bk = ak.parent_bk
left join t10 on t10.parent_bk = ak.parent_bk
left join t11 on t11.parent_bk = ak.parent_bk
left join t12 on t12.parent_bk = ak.parent_bk
left join t13 on t13.parent_bk = ak.parent_bk
left join t14 on t14.parent_bk = ak.parent_bk
left join t15 on t15.parent_bk = ak.parent_bk
left join t16 on t16.parent_bk = ak.parent_bk
left join v_address on v_address.parent_bk = ak.parent_bk
