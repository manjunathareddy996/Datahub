-- RCA checks for SAT_COMMON_ADDRESS (run in BAGIC_PREPROD_CURATED_DB.BGIL_DATA_MODEL).
USE SCHEMA BAGIC_PREPROD_CURATED_DB.BGIL_DATA_MODEL;

----------------------------------------------------------------------------------------------
-- A) OPUS PARTNER: ADDRESS_VARIANT empty.
-- stg2_common_address builds it with CONCAT_WS(' ', DOOR_NUMBER, BUILDING_NAME, ...).
-- Snowflake CONCAT_WS returns NULL when ANY argument is NULL, so one missing part -> NULL,
-- and OBJECT_AGG in sat_multi_source drops NULL values -> {} in the sat.
----------------------------------------------------------------------------------------------
-- A1: how many stg2 rows have at least one address part but ADDRESS_VARIANT is NULL
select count(*) as rows_total,
       count_if(address_variant is null) as variant_null,
       count_if(address_variant is null and coalesce(door_number, building_name, street_name, address_line_1,
                address_line_2, address_line_3, city, state_name, postal_code, country_name) is not null) as variant_null_but_has_parts
from stg2_common_address;

-- A2: what the fixed expression would give (NULL-safe join of the non-null parts)
select address_variant as current_value,
       nullif(upper(array_to_string(array_construct_compact(door_number, building_name, street_name, address_line_1,
              address_line_2, address_line_3, city, state_name, postal_code, country_name), ' ')), '') as fixed_value
from stg2_common_address
limit 20;

----------------------------------------------------------------------------------------------
-- B) MAXIMUS PARTNER: CARE_OF_NAME NULL in sat although ADDRESSEE is filled in source.
-- CARE_OF_NAME comes ONLY from stg2_mp__pd_prop_sp_pv (ADDRESSEE). Run in order and see
-- at which step the values disappear.
----------------------------------------------------------------------------------------------
-- B1: source -> stg2: rows with CARE_OF_NAME, and how many of them have NO LOCATION_HKEY
--     (the key is built from our_office_address / current_permanent_overseas_* / local pin,
--      not from the correspondence_* columns, so it can be NULL while ADDRESSEE is filled)
select count_if(care_of_name is not null) as care_of_rows,
       count_if(care_of_name is not null and location_hkey is null) as care_of_rows_without_key
from stg2_mp__pd_prop_sp_pv;

-- B2: stitched satfeed (only keys changed after the stitch watermark are in this view)
select count(*) as rows_total, count_if(care_of_name is not null) as care_of_rows
from satfeed_mp_sat__common_address;

-- B3: sat rows written by the sp_pv table
select record_source, count(*) as rows_total, count_if(care_of_name is not null) as care_of_rows
from sat_common_address
where startswith(record_source, 'MAXIMUS_PARTNER_')
group by record_source
order by 1;

-- B4: is the sat row the user looked at really from sp_pv? Same party, two different location keys:
--     pd_addr builds LOCATION_HKEY from address1..country, sp_pv from other columns, so the
--     pd_addr location never carries CARE_OF_NAME. Replace the code below.
select 'pd_addr' as src, location_hkey, address_line_1, city, postal_code, care_of_name
from stg2_mp__pd_addr where party_hkey in (select party_hkey from stg2_mp__pd_prop_sp_pv where care_of_name is not null limit 5)
union all
select 'sp_pv', location_hkey, address_line_1, city, postal_code, care_of_name
from stg2_mp__pd_prop_sp_pv where party_hkey in (select party_hkey from stg2_mp__pd_prop_sp_pv where care_of_name is not null limit 5)
order by 2, 1;
