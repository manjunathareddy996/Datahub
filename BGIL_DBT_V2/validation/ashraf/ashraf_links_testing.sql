-- =================================================================================================
-- ASHRAF - LINK TESTING SHEET (BGIL_DBT_V2, schema TRANSACTIONAL)
-- =================================================================================================
-- 7 links assigned to Ashraf for review in BGIL_DBT_V2.
-- How to use: run each link section top to bottom, fill the RESULT SUMMARY of that section, copy it to the tracker.
-- Sections per link:  A data preview + systems | B duplicate / FK-null checks | C referential integrity (FK → hub) | D incremental rerun.
-- Duplicate check = same link HKEY (links are append-only; a link row appears exactly once per unique FK combination).
-- Links have no HASHDIFF — a link row is unique by its PK. FK nulls = rows that automate_dv.link should have rejected.
-- Incremental (D): run D1, then the dbt command in the comment, then D2 to D4. All these links load Opus and/or Maximus incrementally.
-- Fill PASS / FAIL (+ short reason) after each check.
--
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;


-- #################################################################################################
-- ## 01. lnk_claim_party
-- #################################################################################################
--   PK         : CLAIM_PARTY_HKEY
--   FK1        : CLAIM_HKEY   → HUB_CLAIM
--   FK2        : PARTY_HKEY   → HUB_PARTY
--   Systems    : OPUS (Partner) + MAXIMUS (Travel)
--   LOBs       : Opus Partner, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_claim_party
--   A. Systems loaded             : pass
--   B1. Duplicate link key        : pass
--   B2. FK1 null (CLAIM_HKEY)     : pass
--   B3. FK2 null (PARTY_HKEY)     : pass
--   C1. FK1 orphan → HUB_CLAIM    : pass
--   C2. FK2 orphan → HUB_PARTY    : fail(45 missing in opus source stg2_op_lnk__clm_interested_parties__claim_party)
--   E1. Sat child key → link      : pass
--   D.  Incremental               : pass
--   OVERALL (PASS / FAIL)         : pass
--   Remarks                       : needs to be present in cp_partners
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_claim_party limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_PARTY_HKEY) as link_keys from lnk_claim_party group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected (each unique FK combination should appear exactly once)
select CLAIM_PARTY_HKEY, count(*) from lnk_claim_party group by 1 having count(*) > 1;
-- B2. FK1 null — CLAIM_HKEY should never be null (automate_dv.link rejects null-FK rows)
select record_source, count(*) as null_claim_hkey from lnk_claim_party where CLAIM_HKEY is null group by 1;
-- B3. FK2 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_claim_party where PARTY_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every CLAIM_HKEY in the link must exist in HUB_CLAIM; 0 orphan rows expected
select l.CLAIM_PARTY_HKEY, l.CLAIM_HKEY, l.record_source
from lnk_claim_party l
left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_HKEY
where h.CLAIM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_claim_count
from lnk_claim_party l
left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_HKEY
where h.CLAIM_HKEY is null;
-- C2. FK2 orphan check: every PARTY_HKEY in the link must exist in HUB_PARTY; 0 orphan rows expected
select l.CLAIM_PARTY_HKEY, l.PARTY_HKEY, l.record_source, l.load_datetime, h.load_datetime as hub_load, l.record_source
from lnk_claim_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_party_count
from lnk_claim_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- ---- E. SAT-CHILD KEY CHECK (lnk_claim_party only) ------------------------------------------
-- LNK_CLAIM_PARTY has one child satellite: sat_lnk_claim_party_role (keyed on CLAIM_PARTY_HKEY,
-- carries CLAIM_PARTY_HKEY as an extra column). Every CLAIM_PARTY_HKEY in the sat must exist in the link.
-- E1. sat child key orphan check: 0 rows expected
select s.CLAIM_PARTY_HKEY, s.CLAIM_PARTY_HKEY, s.source_system
from sat_lnk_claim_party_role s
left join lnk_claim_party l on s.CLAIM_PARTY_HKEY = l.CLAIM_PARTY_HKEY
where l.CLAIM_PARTY_HKEY is null
limit 100;
-- E1 count: 0 expected
select count(*) as sat_keys_missing_from_link
from sat_lnk_claim_party_role s
left join lnk_claim_party l on s.CLAIM_PARTY_HKEY = l.CLAIM_PARTY_HKEY
where l.CLAIM_PARTY_HKEY is null;
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_PARTY_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_claim_party;
-- >>> now run:  dbt run --select lnk_claim_party
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_claim_party where dbt_run_ts = (select max(dbt_run_ts) from lnk_claim_party);
-- D3. duplicate keys after the rerun: 0 rows expected
select CLAIM_PARTY_HKEY, count(*) from lnk_claim_party group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct CLAIM_PARTY_HKEY) as keys_after from lnk_claim_party;


-- #################################################################################################
-- ## 02. lnk_party_channel
-- #################################################################################################
--   PK         : PARTY_CHANNEL_HKEY
--   FK1        : PARTY_HKEY                → HUB_PARTY
--   FK2        : DISTRIBUTION_CHANNEL_HKEY → HUB_DISTRIBUTION_CHANNEL
--   Systems    : OPUS (Partner) + MAXIMUS (Partner, Travel)
--   LOBs       : Opus Partner, Maximus Partner, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_party_channel
--   A. Systems loaded                      : pass
--   B1. Duplicate link key                 : pass
--   B2. FK1 null (PARTY_HKEY)              : pass
--   B3. FK2 null (DISTRIBUTION_CHANNEL_HKEY): pass
--   C1. FK1 orphan → HUB_PARTY             : pass
--   C2. FK2 orphan → HUB_DISTRIBUTION_CHANNEL: pass
--   OVERALL (PASS / FAIL)                  : pass
--   Remarks                                : na
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_party_channel limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct PARTY_CHANNEL_HKEY) as link_keys from lnk_party_channel group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PARTY_CHANNEL_HKEY, count(*) from lnk_party_channel group by 1 having count(*) > 1;
-- B2. FK1 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_party_channel where PARTY_HKEY is null group by 1;
-- B3. FK2 null — DISTRIBUTION_CHANNEL_HKEY should never be null
select record_source, count(*) as null_channel_hkey from lnk_party_channel where DISTRIBUTION_CHANNEL_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_CHANNEL_HKEY, l.PARTY_HKEY, l.record_source
from lnk_party_channel l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_channel l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- C2. FK2 orphan check: every DISTRIBUTION_CHANNEL_HKEY must exist in HUB_DISTRIBUTION_CHANNEL; 0 orphan rows expected
select l.PARTY_CHANNEL_HKEY, l.DISTRIBUTION_CHANNEL_HKEY, l.record_source
from lnk_party_channel l
left join hub_distribution_channel h on l.DISTRIBUTION_CHANNEL_HKEY = h.DISTRIBUTION_CHANNEL_HKEY
where h.DISTRIBUTION_CHANNEL_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_channel_count
from lnk_party_channel l
left join hub_distribution_channel h on l.DISTRIBUTION_CHANNEL_HKEY = h.DISTRIBUTION_CHANNEL_HKEY
where h.DISTRIBUTION_CHANNEL_HKEY is null;
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_CHANNEL_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_party_channel;
-- >>> now run:  dbt run --select lnk_party_channel
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_party_channel where dbt_run_ts = (select max(dbt_run_ts) from lnk_party_channel);
-- D3. duplicate keys after the rerun: 0 rows expected
select PARTY_CHANNEL_HKEY, count(*) from lnk_party_channel group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PARTY_CHANNEL_HKEY) as keys_after from lnk_party_channel;


-- #################################################################################################
-- ## 03. lnk_party_location
-- #################################################################################################
--   PK         : PARTY_LOCATION_HKEY
--   FK1        : PARTY_HKEY    → HUB_PARTY
--   FK2        : LOCATION_HKEY → HUB_LOCATION
--   Systems    : OPUS (Partner, Travel) + MAXIMUS (Partner, Travel)
--   LOBs       : Opus Partner, Opus Travel, Maximus Partner, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_party_location
--   A. Systems loaded             : pass
--   B1. Duplicate link key        : pass
--   B2. FK1 null (PARTY_HKEY)     : pass
--   B3. FK2 null (LOCATION_HKEY)  : pass
--   C1. FK1 orphan → HUB_PARTY    : pass
--   C2. FK2 orphan → HUB_LOCATION : pass (hub_location refresh requried since max(load_date) = 09-12-26, missing from 10-12-26)
--   OVERALL (PASS / FAIL)         : pass
--   Remarks                       : na
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_party_location limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct PARTY_LOCATION_HKEY) as link_keys from lnk_party_location group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PARTY_LOCATION_HKEY, count(*) from lnk_party_location group by 1 having count(*) > 1;
-- B2. FK1 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_party_location where PARTY_HKEY is null group by 1;
-- B3. FK2 null — LOCATION_HKEY should never be null
select record_source, count(*) as null_location_hkey from lnk_party_location where LOCATION_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_LOCATION_HKEY, l.PARTY_HKEY, l.record_source
from lnk_party_location l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;

WITH SOURCE_DATA AS (
    SELECT PARTY_HKEY,
           'stg2_op_lnk__azbj_partner_extn__party_location' AS SOURCE_NAME
    FROM INTERMEDIATE.stg2_op_lnk__azbj_partner_extn__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_op_lnk__bjaz_clm_supp_extn__party_location'
    FROM INTERMEDIATE.stg2_op_lnk__bjaz_clm_supp_extn__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_op_lnk__bjaz_cp_address_link__party_location'
    FROM INTERMEDIATE.stg2_op_lnk__bjaz_cp_address_link__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_op_lnk__clm_suppliers__party_location'
    FROM INTERMEDIATE.stg2_op_lnk__clm_suppliers__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_op_lnk__cp_partners__party_location'
    FROM INTERMEDIATE.stg2_op_lnk__cp_partners__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_op_lnk__ocp_interested_parties__party_location'
    FROM INTERMEDIATE.stg2_op_lnk__ocp_interested_parties__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_ot_lnk__bjaz_trv_loader_data__party_location'
    FROM INTERMEDIATE.stg2_ot_lnk__bjaz_trv_loader_data__party_location

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_ot_lnk__bjaz_trv_loader_data__party_location_2'
    FROM INTERMEDIATE.stg2_ot_lnk__bjaz_trv_loader_data__party_location_2

    UNION ALL
    SELECT PARTY_HKEY,
           'stg2_ot_lnk__bjaz_trv_loader_log_table__party_location'
    FROM INTERMEDIATE.stg2_ot_lnk__bjaz_trv_loader_log_table__party_location
),

ORPHANS AS (
    SELECT l.PARTY_LOCATION_HKEY,
           l.PARTY_HKEY,
           l.RECORD_SOURCE
    FROM LNK_PARTY_LOCATION l
    LEFT JOIN HUB_PARTY h
        ON l.PARTY_HKEY = h.PARTY_HKEY
    WHERE h.PARTY_HKEY IS NULL
)

SELECT
    o.PARTY_LOCATION_HKEY,
    o.PARTY_HKEY,
    o.RECORD_SOURCE,
    COALESCE(
        LISTAGG(DISTINCT s.SOURCE_NAME, ', ')
            WITHIN GROUP (ORDER BY s.SOURCE_NAME),
        'NOT FOUND IN CURRENT STG2'
    ) AS SOURCE_NAME
FROM ORPHANS o
LEFT JOIN SOURCE_DATA s
    ON o.PARTY_HKEY = s.PARTY_HKEY
GROUP BY
    o.PARTY_LOCATION_HKEY,
    o.PARTY_HKEY,
    o.RECORD_SOURCE;

select * from intermediate.stg_ot__bjaz_trv_loader_data

-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_location l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- C2. FK2 orphan check: every LOCATION_HKEY must exist in HUB_LOCATION; 0 orphan rows expected
select l.PARTY_LOCATION_HKEY, l.LOCATION_HKEY, l.record_source, l.load_datetime
from lnk_party_location l
left join hub_location h on l.LOCATION_HKEY = h.LOCATION_HKEY
where h.LOCATION_HKEY is null order by l.load_datetime asc
limit 100;

select max(load_datetime) from hub_location;
-- C2 count: 0 expected
select count(*) as orphan_location_count
from lnk_party_location l
left join hub_location h on l.LOCATION_HKEY = h.LOCATION_HKEY
where h.LOCATION_HKEY is null;

-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_LOCATION_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_party_location;
-- >>> now run:  dbt run --select lnk_party_location
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_party_location where dbt_run_ts = (select max(dbt_run_ts) from lnk_party_location);
-- D3. duplicate keys after the rerun: 0 rows expected
select PARTY_LOCATION_HKEY, count(*) from lnk_party_location group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PARTY_LOCATION_HKEY) as keys_after from lnk_party_location;


-- #################################################################################################
-- ## 04. lnk_party_org_unit
-- #################################################################################################
--   PK         : PARTY_ORG_UNIT_HKEY
--   FK1        : PARTY_HKEY    → HUB_PARTY
--   FK2        : ORG_UNIT_HKEY → HUB_ORG_UNIT
--   Systems    : OPUS (Partner) + MAXIMUS (Partner, Travel)
--   LOBs       : Opus Partner, Maximus Partner, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_party_org_unit
--   A. Systems loaded             : pass
--   B1. Duplicate link key        : pass
--   B2. FK1 null (PARTY_HKEY)     : pass
--   B3. FK2 null (ORG_UNIT_HKEY)  : pass
--   C1. FK1 orphan → HUB_PARTY    : fail (old records from kyc not getting in maximus source ex : HUB_PARTY|PI31860259)
--   C2. FK2 orphan → HUB_ORG_UNIT : pass
--   OVERALL (PASS / FAIL)         : pass
--   Remarks                       : na
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_party_org_unit limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct PARTY_ORG_UNIT_HKEY) as link_keys from lnk_party_org_unit group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PARTY_ORG_UNIT_HKEY, count(*) from lnk_party_org_unit group by 1 having count(*) > 1;
-- B2. FK1 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_party_org_unit where PARTY_HKEY is null group by 1;
-- B3. FK2 null — ORG_UNIT_HKEY should never be null
select record_source, count(*) as null_org_unit_hkey from lnk_party_org_unit where ORG_UNIT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_ORG_UNIT_HKEY, l.PARTY_HKEY, l.record_source, l.load_datetime
from lnk_party_org_unit l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null order by l.load_datetime desc
limit 100;

select * from intermediate.stg2_op_lnk__bjaz_t_kyc_details__party_org_unit where party_hkey = to_binary('7D291AF2B7419459C6E611CE1401D551', 'hex');
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_org_unit l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- C2. FK2 orphan check: every ORG_UNIT_HKEY must exist in HUB_ORG_UNIT; 0 orphan rows expected
select l.PARTY_ORG_UNIT_HKEY, l.ORG_UNIT_HKEY, l.record_source
from lnk_party_org_unit l
left join hub_org_unit h on l.ORG_UNIT_HKEY = h.ORG_UNIT_HKEY
where h.ORG_UNIT_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_org_unit_count
from lnk_party_org_unit l
left join hub_org_unit h on l.ORG_UNIT_HKEY = h.ORG_UNIT_HKEY
where h.ORG_UNIT_HKEY is null;

-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_ORG_UNIT_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_party_org_unit;
-- >>> now run:  dbt run --select lnk_party_org_unit
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_party_org_unit where dbt_run_ts = (select max(dbt_run_ts) from lnk_party_org_unit);
-- D3. duplicate keys after the rerun: 0 rows expected
select PARTY_ORG_UNIT_HKEY, count(*) from lnk_party_org_unit group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PARTY_ORG_UNIT_HKEY) as keys_after from lnk_party_org_unit;


-- #################################################################################################
-- ## 05. lnk_party_payment_instrument
-- #################################################################################################
--   PK         : PARTY_PAYMENT_INSTRUMENT_HKEY
--   FK1        : PARTY_HKEY              → HUB_PARTY
--   FK2        : PAYMENT_INSTRUMENT_HKEY → HUB_PAYMENT_INSTRUMENT
--   Systems    : MAXIMUS (Partner)
--   LOBs       : Maximus Partner
--   Incremental: YES (incremental model — still check for no re-inserts)
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_party_payment_instrument
--   A. Systems loaded                         : pass
--   B1. Duplicate link key                    : pass
--   B2. FK1 null (PARTY_HKEY)                 : pass
--   B3. FK2 null (PAYMENT_INSTRUMENT_HKEY)    : pass
--   C1. FK1 orphan → HUB_PARTY                : pass
--   C2. FK2 orphan → HUB_PAYMENT_INSTRUMENT   : fail
--   OVERALL (PASS / FAIL)                     : pass
--   Remarks                                   : na
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_party_payment_instrument limit 100;
-- A. systems loaded: MAXIMUS (only Maximus Partner feeds this link)
select record_source, count(*) as rows_, count(distinct PARTY_PAYMENT_INSTRUMENT_HKEY) as link_keys from lnk_party_payment_instrument group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PARTY_PAYMENT_INSTRUMENT_HKEY, count(*) from lnk_party_payment_instrument group by 1 having count(*) > 1;
-- B2. FK1 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_party_payment_instrument where PARTY_HKEY is null group by 1;
-- B3. FK2 null — PAYMENT_INSTRUMENT_HKEY should never be null
select record_source, count(*) as null_payment_instrument_hkey from lnk_party_payment_instrument where PAYMENT_INSTRUMENT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_PAYMENT_INSTRUMENT_HKEY, l.PARTY_HKEY, l.record_source
from lnk_party_payment_instrument l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_payment_instrument l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- C2. FK2 orphan check: every PAYMENT_INSTRUMENT_HKEY must exist in HUB_PAYMENT_INSTRUMENT; 0 orphan rows expected
select l.PARTY_PAYMENT_INSTRUMENT_HKEY, l.PAYMENT_INSTRUMENT_HKEY, l.record_source
from lnk_party_payment_instrument l
left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_HKEY
where h.PAYMENT_INSTRUMENT_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_payment_instrument_count
from lnk_party_payment_instrument l
left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_HKEY
where h.PAYMENT_INSTRUMENT_HKEY is null;

-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_PAYMENT_INSTRUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_party_payment_instrument;
-- >>> now run:  dbt run --select lnk_party_payment_instrument
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_party_payment_instrument where dbt_run_ts = (select max(dbt_run_ts) from lnk_party_payment_instrument);
-- D3. duplicate keys after the rerun: 0 rows expected
select PARTY_PAYMENT_INSTRUMENT_HKEY, count(*) from lnk_party_payment_instrument group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PARTY_PAYMENT_INSTRUMENT_HKEY) as keys_after from lnk_party_payment_instrument;


-- #################################################################################################
-- ## 06. lnk_party_relationship
-- #################################################################################################
--   PK         : PARTY_RELATIONSHIP_HKEY
--   FK1        : PARTY_HKEY         → HUB_PARTY
--   FK2        : RELATED_PARTY_HKEY → HUB_PARTY  (self-referential: both FKs join to the same hub)
--   Systems    : MAXIMUS (Partner)
--   LOBs       : Maximus Partner
--   Incremental: YES (incremental model — still check for no re-inserts)
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_party_relationship
--   A. Systems loaded                 : pass
--   B1. Duplicate link key            : pass
--   B2. FK1 null (PARTY_HKEY)         : pass
--   B3. FK2 null (RELATED_PARTY_HKEY) : pass
--   C1. FK1 orphan → HUB_PARTY        : pass
--   C2. FK2 orphan → HUB_PARTY        : (fail (party_code is not supposed to be a partner) - 2409 -> EMP9008 ,1544 -> EMP13158, 4573 -> EM00006639)
--   OVERALL (PASS / FAIL)             : pass
--   Remarks                           : source issue
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_party_relationship limit 100;
-- A. systems loaded: MAXIMUS (only Maximus Partner feeds this link)
select record_source, count(*) as rows_, count(distinct PARTY_RELATIONSHIP_HKEY) as link_keys from lnk_party_relationship group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PARTY_RELATIONSHIP_HKEY, count(*) from lnk_party_relationship group by 1 having count(*) > 1;
-- B2. FK1 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_party_relationship where PARTY_HKEY is null group by 1;
-- B3. FK2 null — RELATED_PARTY_HKEY should never be null
select record_source, count(*) as null_related_party_hkey from lnk_party_relationship where RELATED_PARTY_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_RELATIONSHIP_HKEY, l.PARTY_HKEY, l.record_source
from lnk_party_relationship l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_relationship l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;
-- C2. FK2 orphan check (self-referential): every RELATED_PARTY_HKEY must also exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_RELATIONSHIP_HKEY, l.RELATED_PARTY_HKEY, l.record_source
from lnk_party_relationship l
left join hub_party h on l.RELATED_PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_related_party_count
from lnk_party_relationship l
left join hub_party h on l.RELATED_PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;

    select
    nullif(trim(to_varchar("PARTY_CODE")), '') as party_code,
    nullif(trim(to_varchar("FOREIGN_KEY")), '') as foreign_key,
    from bagic_prod_mirror_db.maxi_raw.BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_RELATED_PARTY where party_code is not null;


-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_RELATIONSHIP_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_party_relationship;
-- >>> now run:  dbt run --select lnk_party_relationship
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_party_relationship where dbt_run_ts = (select max(dbt_run_ts) from lnk_party_relationship);
-- D3. duplicate keys after the rerun: 0 rows expected
select PARTY_RELATIONSHIP_HKEY, count(*) from lnk_party_relationship group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PARTY_RELATIONSHIP_HKEY) as keys_after from lnk_party_relationship;


-- #################################################################################################
-- ## 07. lnk_risk_object_party
-- #################################################################################################
--   PK         : RISK_OBJECT_PARTY_HKEY
--   FK1        : RISK_OBJECT_HKEY → HUB_RISK_OBJECT
--   FK2        : PARTY_HKEY       → HUB_PARTY
--   Systems    : OPUS (Partner, Travel) + MAXIMUS (Travel)
--   LOBs       : Opus Partner, Opus Travel, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_risk_object_party
--   A. Systems loaded                  : pass
--   B1. Duplicate link key             : pass
--   B2. FK1 null (RISK_OBJECT_HKEY)    : pass
--   B3. FK2 null (PARTY_HKEY)          : pass
--   C1. FK1 orphan → HUB_RISK_OBJECT   : pass
--   C2. FK2 orphan → HUB_PARTY         : fail (stg2_op_lnk__clm_interested_parties__risk_object_party 45 pk is not present in cp_partners)
--   OVERALL (PASS / FAIL)              : pass
--   Remarks                            : na
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_risk_object_party limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct RISK_OBJECT_PARTY_HKEY) as link_keys from lnk_risk_object_party group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select RISK_OBJECT_PARTY_HKEY, count(*) from lnk_risk_object_party group by 1 having count(*) > 1;
-- B2. FK1 null — RISK_OBJECT_HKEY should never be null
select record_source, count(*) as null_risk_object_hkey from lnk_risk_object_party where RISK_OBJECT_HKEY is null group by 1;
-- B3. FK2 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_risk_object_party where PARTY_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every RISK_OBJECT_HKEY must exist in HUB_RISK_OBJECT; 0 orphan rows expected
select l.RISK_OBJECT_PARTY_HKEY, l.RISK_OBJECT_HKEY, l.record_source
from lnk_risk_object_party l
left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_HKEY
where h.RISK_OBJECT_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_risk_object_count
from lnk_risk_object_party l
left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_HKEY
where h.RISK_OBJECT_HKEY is null;
-- C2. FK2 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.RISK_OBJECT_PARTY_HKEY, l.PARTY_HKEY, l.record_source
from lnk_risk_object_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_party_count
from lnk_risk_object_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null;

select * from intermediate.stg2_op_lnk__clm_interested_parties__risk_object_party where party_hkey = to_binary('D0DD553CE769C46CA2E5D6CEC907FD0E', 'hex')

-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_PARTY_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_risk_object_party;
-- >>> now run:  dbt run --select lnk_risk_object_party
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_risk_object_party where dbt_run_ts = (select max(dbt_run_ts) from lnk_risk_object_party);
-- D3. duplicate keys after the rerun: 0 rows expected
select RISK_OBJECT_PARTY_HKEY, count(*) from lnk_risk_object_party group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct RISK_OBJECT_PARTY_HKEY) as keys_after from lnk_risk_object_party;


-- #################################################################################################
-- ## 08. lnk_policy_coverage_risk
-- #################################################################################################
--   PK         : POLICY_COVERAGE_RISK_HKEY
--   FK1        : POLICY_HKEY       → HUB_POLICY       (hub PK: POLICY_HKEY)
--   FK2        : COVERAGE_HKEY     → HUB_COVERAGE     (hub PK: COVERAGE_HKEY)
--   FK3        : RISK_OBJECT_HKEY  → HUB_RISK_OBJECT  (hub PK: RISK_OBJECT_HKEY)
--   Systems    : OPUS (Travel) + MAXIMUS (Travel)
--   LOBs       : Opus Travel, Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_policy_coverage_risk
--   A. Systems loaded                   : 
--   B1. Duplicate link key              : 
--   B2. FK1 null (POLICY_HKEY)          : 
--   B3. FK2 null (COVERAGE_HKEY)        : 
--   B4. FK3 null (RISK_OBJECT_HKEY)     : 
--   C1. FK1 orphan → HUB_POLICY         : 
--   C2. FK2 orphan → HUB_COVERAGE       : 
--   C3. FK3 orphan → HUB_RISK_OBJECT    : 
--   C4. PK check (proc)                 : 
--   D.  Incremental                     : 
--   OVERALL (PASS / FAIL)               : 
--   Remarks                             : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_policy_coverage_risk limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct POLICY_COVERAGE_RISK_HKEY) as link_keys from lnk_policy_coverage_risk group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select POLICY_COVERAGE_RISK_HKEY, count(*) from lnk_policy_coverage_risk group by 1 having count(*) > 1;
-- B2. FK1 null — POLICY_HKEY should never be null
select record_source, count(*) as null_policy_hkey from lnk_policy_coverage_risk where POLICY_HKEY is null group by 1;
-- B3. FK2 null — COVERAGE_HKEY should never be null
select record_source, count(*) as null_coverage_hkey from lnk_policy_coverage_risk where COVERAGE_HKEY is null group by 1;
-- B4. FK3 null — RISK_OBJECT_HKEY should never be null
select record_source, count(*) as null_risk_object_hkey from lnk_policy_coverage_risk where RISK_OBJECT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every POLICY_HKEY must exist in HUB_POLICY; 0 orphan rows expected
select l.POLICY_COVERAGE_RISK_HKEY, l.POLICY_HKEY, l.record_source
from lnk_policy_coverage_risk l
left join hub_policy h on l.POLICY_HKEY = h.POLICY_HKEY
where h.POLICY_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_policy_count from lnk_policy_coverage_risk l left join hub_policy h on l.POLICY_HKEY = h.POLICY_HKEY where h.POLICY_HKEY is null;
-- C2. FK2 orphan check: every COVERAGE_HKEY must exist in HUB_COVERAGE; 0 orphan rows expected
select l.POLICY_COVERAGE_RISK_HKEY, l.COVERAGE_HKEY, l.record_source
from lnk_policy_coverage_risk l
left join hub_coverage h on l.COVERAGE_HKEY = h.COVERAGE_HKEY
where h.COVERAGE_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_coverage_count from lnk_policy_coverage_risk l left join hub_coverage h on l.COVERAGE_HKEY = h.COVERAGE_HKEY where h.COVERAGE_HKEY is null;
-- C3. FK3 orphan check: every RISK_OBJECT_HKEY must exist in HUB_RISK_OBJECT; 0 orphan rows expected
select l.POLICY_COVERAGE_RISK_HKEY, l.RISK_OBJECT_HKEY, l.record_source
from lnk_policy_coverage_risk l
left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_HKEY
where h.RISK_OBJECT_HKEY is null limit 100;
-- C3 count: 0 expected
select count(*) as orphan_risk_object_count from lnk_policy_coverage_risk l left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_HKEY where h.RISK_OBJECT_HKEY is null;
-- C4. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_policy_coverage_risk');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_COVERAGE_RISK_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_policy_coverage_risk;
-- >>> now run:  dbt run --select lnk_policy_coverage_risk
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_policy_coverage_risk where dbt_run_ts = (select max(dbt_run_ts) from lnk_policy_coverage_risk);
-- D3. duplicate keys after the rerun: 0 rows expected
select POLICY_COVERAGE_RISK_HKEY, count(*) from lnk_policy_coverage_risk group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct POLICY_COVERAGE_RISK_HKEY) as keys_after from lnk_policy_coverage_risk;


-- #################################################################################################
-- ## 09. lnk_proposal_assessment
-- #################################################################################################
--   PK         : PROPOSAL_ASSESSMENT_HKEY
--   FK1        : PROPOSAL_HKEY    → HUB_PROPOSAL    (hub PK: PROPOSAL_HKEY)
--   FK2        : ASSESSMENT_HKEY  → HUB_ASSESSMENT  (hub PK: ASSESSMENT_HKEY)
--   Systems    : OPUS (Travel)
--   LOBs       : Opus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_proposal_assessment
--   A. Systems loaded                 : 
--   B1. Duplicate link key            : 
--   B2. FK1 null (PROPOSAL_HKEY)      : 
--   B3. FK2 null (ASSESSMENT_HKEY)    : 
--   C1. FK1 orphan → HUB_PROPOSAL     : 
--   C2. FK2 orphan → HUB_ASSESSMENT   : 
--   C3. PK check (proc)               : 
--   D.  Incremental                   : 
--   OVERALL (PASS / FAIL)             : 
--   Remarks                           : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_proposal_assessment limit 100;
-- A. systems loaded: OPUS
select record_source, count(*) as rows_, count(distinct PROPOSAL_ASSESSMENT_HKEY) as link_keys from lnk_proposal_assessment group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PROPOSAL_ASSESSMENT_HKEY, count(*) from lnk_proposal_assessment group by 1 having count(*) > 1;
-- B2. FK1 null — PROPOSAL_HKEY should never be null
select record_source, count(*) as null_proposal_hkey from lnk_proposal_assessment where PROPOSAL_HKEY is null group by 1;
-- B3. FK2 null — ASSESSMENT_HKEY should never be null
select record_source, count(*) as null_assessment_hkey from lnk_proposal_assessment where ASSESSMENT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PROPOSAL_HKEY must exist in HUB_PROPOSAL; 0 orphan rows expected
select l.PROPOSAL_ASSESSMENT_HKEY, l.PROPOSAL_HKEY, l.record_source
from lnk_proposal_assessment l
left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY
where h.PROPOSAL_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_proposal_count from lnk_proposal_assessment l left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY where h.PROPOSAL_HKEY is null;
-- C2. FK2 orphan check: every ASSESSMENT_HKEY must exist in HUB_ASSESSMENT; 0 orphan rows expected
select l.PROPOSAL_ASSESSMENT_HKEY, l.ASSESSMENT_HKEY, l.record_source
from lnk_proposal_assessment l
left join hub_assessment h on l.ASSESSMENT_HKEY = h.ASSESSMENT_HKEY
where h.ASSESSMENT_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_assessment_count from lnk_proposal_assessment l left join hub_assessment h on l.ASSESSMENT_HKEY = h.ASSESSMENT_HKEY where h.ASSESSMENT_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_proposal_assessment');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PROPOSAL_ASSESSMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_proposal_assessment;
-- >>> now run:  dbt run --select lnk_proposal_assessment
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_proposal_assessment where dbt_run_ts = (select max(dbt_run_ts) from lnk_proposal_assessment);
-- D3. duplicate keys after the rerun: 0 rows expected
select PROPOSAL_ASSESSMENT_HKEY, count(*) from lnk_proposal_assessment group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PROPOSAL_ASSESSMENT_HKEY) as keys_after from lnk_proposal_assessment;


-- #################################################################################################
-- ## 10. lnk_proposal_party
-- #################################################################################################
--   PK         : PROPOSAL_PARTY_HKEY
--   FK1        : PROPOSAL_HKEY  → HUB_PROPOSAL  (hub PK: PROPOSAL_HKEY)
--   FK2        : PARTY_HKEY     → HUB_PARTY     (hub PK: PARTY_HKEY)
--   Systems    : OPUS (Travel)
--   LOBs       : Opus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_proposal_party
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (PROPOSAL_HKEY)  : 
--   B3. FK2 null (PARTY_HKEY)     : 
--   C1. FK1 orphan → HUB_PROPOSAL : 
--   C2. FK2 orphan → HUB_PARTY    : 
--   C3. PK check (proc)           : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_proposal_party limit 100;
-- A. systems loaded: OPUS
select record_source, count(*) as rows_, count(distinct PROPOSAL_PARTY_HKEY) as link_keys from lnk_proposal_party group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PROPOSAL_PARTY_HKEY, count(*) from lnk_proposal_party group by 1 having count(*) > 1;
-- B2. FK1 null — PROPOSAL_HKEY should never be null
select record_source, count(*) as null_proposal_hkey from lnk_proposal_party where PROPOSAL_HKEY is null group by 1;
-- B3. FK2 null — PARTY_HKEY should never be null
select record_source, count(*) as null_party_hkey from lnk_proposal_party where PARTY_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PROPOSAL_HKEY must exist in HUB_PROPOSAL; 0 orphan rows expected
select l.PROPOSAL_PARTY_HKEY, l.PROPOSAL_HKEY, l.record_source
from lnk_proposal_party l
left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY
where h.PROPOSAL_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_proposal_count from lnk_proposal_party l left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY where h.PROPOSAL_HKEY is null;
-- C2. FK2 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.PROPOSAL_PARTY_HKEY, l.PARTY_HKEY, l.record_source
from lnk_proposal_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY
where h.PARTY_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_party_count from lnk_proposal_party l left join hub_party h on l.PARTY_HKEY = h.PARTY_HKEY where h.PARTY_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_proposal_party');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PROPOSAL_PARTY_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_proposal_party;
-- >>> now run:  dbt run --select lnk_proposal_party
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_proposal_party where dbt_run_ts = (select max(dbt_run_ts) from lnk_proposal_party);
-- D3. duplicate keys after the rerun: 0 rows expected
select PROPOSAL_PARTY_HKEY, count(*) from lnk_proposal_party group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PROPOSAL_PARTY_HKEY) as keys_after from lnk_proposal_party;


-- #################################################################################################
-- ## 11. lnk_proposal_policy
-- #################################################################################################
--   PK         : PROPOSAL_POLICY_HKEY
--   FK1        : PROPOSAL_HKEY  → HUB_PROPOSAL  (hub PK: PROPOSAL_HKEY)
--   FK2        : POLICY_HKEY    → HUB_POLICY    (hub PK: POLICY_HKEY)
--   Systems    : OPUS (Travel)
--   LOBs       : Opus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_proposal_policy
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (PROPOSAL_HKEY)  : 
--   B3. FK2 null (POLICY_HKEY)    : 
--   C1. FK1 orphan → HUB_PROPOSAL : 
--   C2. FK2 orphan → HUB_POLICY   : 
--   C3. PK check (proc)           : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_proposal_policy limit 100;
-- A. systems loaded: OPUS
select record_source, count(*) as rows_, count(distinct PROPOSAL_POLICY_HKEY) as link_keys from lnk_proposal_policy group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select PROPOSAL_POLICY_HKEY, count(*) from lnk_proposal_policy group by 1 having count(*) > 1;
-- B2. FK1 null — PROPOSAL_HKEY should never be null
select record_source, count(*) as null_proposal_hkey from lnk_proposal_policy where PROPOSAL_HKEY is null group by 1;
-- B3. FK2 null — POLICY_HKEY should never be null
select record_source, count(*) as null_policy_hkey from lnk_proposal_policy where POLICY_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every PROPOSAL_HKEY must exist in HUB_PROPOSAL; 0 orphan rows expected
select l.PROPOSAL_POLICY_HKEY, l.PROPOSAL_HKEY, l.record_source
from lnk_proposal_policy l
left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY
where h.PROPOSAL_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_proposal_count from lnk_proposal_policy l left join hub_proposal h on l.PROPOSAL_HKEY = h.PROPOSAL_HKEY where h.PROPOSAL_HKEY is null;
-- C2. FK2 orphan check: every POLICY_HKEY must exist in HUB_POLICY; 0 orphan rows expected
select l.PROPOSAL_POLICY_HKEY, l.POLICY_HKEY, l.record_source
from lnk_proposal_policy l
left join hub_policy h on l.POLICY_HKEY = h.POLICY_HKEY
where h.POLICY_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_policy_count from lnk_proposal_policy l left join hub_policy h on l.POLICY_HKEY = h.POLICY_HKEY where h.POLICY_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_proposal_policy');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PROPOSAL_POLICY_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_proposal_policy;
-- >>> now run:  dbt run --select lnk_proposal_policy
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_proposal_policy where dbt_run_ts = (select max(dbt_run_ts) from lnk_proposal_policy);
-- D3. duplicate keys after the rerun: 0 rows expected
select PROPOSAL_POLICY_HKEY, count(*) from lnk_proposal_policy group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct PROPOSAL_POLICY_HKEY) as keys_after from lnk_proposal_policy;


-- #################################################################################################
-- ## 12. lnk_claim_document
-- #################################################################################################
--   PK         : CLAIM_DOCUMENT_HKEY
--   FK1        : CLAIM_HKEY     → HUB_CLAIM     (hub PK: CLAIM_HKEY)
--   FK2        : DOCUMENT_HKEY  → HUB_DOCUMENT  (hub PK: DOCUMENT_HKEY)
--   Systems    : MAXIMUS (Travel)
--   LOBs       : Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_claim_document
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (CLAIM_HKEY)     : 
--   B3. FK2 null (DOCUMENT_HKEY)  : 
--   C1. FK1 orphan → HUB_CLAIM    : 
--   C2. FK2 orphan → HUB_DOCUMENT : 
--   C3. PK check (proc)           : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_claim_document limit 100;
-- A. systems loaded: MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_DOCUMENT_HKEY) as link_keys from lnk_claim_document group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select CLAIM_DOCUMENT_HKEY, count(*) from lnk_claim_document group by 1 having count(*) > 1;
-- B2. FK1 null — CLAIM_HKEY should never be null
select record_source, count(*) as null_claim_hkey from lnk_claim_document where CLAIM_HKEY is null group by 1;
-- B3. FK2 null — DOCUMENT_HKEY should never be null
select record_source, count(*) as null_document_hkey from lnk_claim_document where DOCUMENT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every CLAIM_HKEY must exist in HUB_CLAIM; 0 orphan rows expected
select l.CLAIM_DOCUMENT_HKEY, l.CLAIM_HKEY, l.record_source
from lnk_claim_document l
left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_HKEY
where h.CLAIM_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_claim_count from lnk_claim_document l left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_HKEY where h.CLAIM_HKEY is null;
-- C2. FK2 orphan check: every DOCUMENT_HKEY must exist in HUB_DOCUMENT; 0 orphan rows expected
select l.CLAIM_DOCUMENT_HKEY, l.DOCUMENT_HKEY, l.record_source
from lnk_claim_document l
left join hub_document h on l.DOCUMENT_HKEY = h.DOCUMENT_HKEY
where h.DOCUMENT_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_document_count from lnk_claim_document l left join hub_document h on l.DOCUMENT_HKEY = h.DOCUMENT_HKEY where h.DOCUMENT_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_claim_document');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_claim_document;
-- >>> now run:  dbt run --select lnk_claim_document
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_claim_document where dbt_run_ts = (select max(dbt_run_ts) from lnk_claim_document);
-- D3. duplicate keys after the rerun: 0 rows expected
select CLAIM_DOCUMENT_HKEY, count(*) from lnk_claim_document group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct CLAIM_DOCUMENT_HKEY) as keys_after from lnk_claim_document;


-- #################################################################################################
-- ## 13. lnk_fintxn_instrument
-- #################################################################################################
--   PK         : FINTXN_INSTRUMENT_HKEY
--   FK1        : FINANCIAL_TRANSACTION_HKEY  → HUB_FINANCIAL_TRANSACTION  (hub PK: FINANCIAL_TRANSACTION_HKEY)
--   FK2        : PAYMENT_INSTRUMENT_HKEY     → HUB_PAYMENT_INSTRUMENT     (hub PK: PAYMENT_INSTRUMENT_HKEY)
--   Systems    : MAXIMUS (Travel)
--   LOBs       : Maximus Travel
--   Incremental: YES
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   lnk_fintxn_instrument
--   A. Systems loaded                              : 
--   B1. Duplicate link key                         : 
--   B2. FK1 null (FINANCIAL_TRANSACTION_HKEY)      : 
--   B3. FK2 null (PAYMENT_INSTRUMENT_HKEY)         : 
--   C1. FK1 orphan → HUB_FINANCIAL_TRANSACTION     : 
--   C2. FK2 orphan → HUB_PAYMENT_INSTRUMENT        : 
--   C3. PK check (proc)                            : 
--   D.  Incremental                                : 
--   OVERALL (PASS / FAIL)                          : 
--   Remarks                                        : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from lnk_fintxn_instrument limit 100;
-- A. systems loaded: MAXIMUS
select record_source, count(*) as rows_, count(distinct FINTXN_INSTRUMENT_HKEY) as link_keys from lnk_fintxn_instrument group by 1;
-- ---- B. DUPLICATE AND FK-NULL CHECKS --------------------------------------------------------
-- B1. duplicate link key: 0 rows expected
select FINTXN_INSTRUMENT_HKEY, count(*) from lnk_fintxn_instrument group by 1 having count(*) > 1;
-- B2. FK1 null — FINANCIAL_TRANSACTION_HKEY should never be null
select record_source, count(*) as null_fintxn_hkey from lnk_fintxn_instrument where FINANCIAL_TRANSACTION_HKEY is null group by 1;
-- B3. FK2 null — PAYMENT_INSTRUMENT_HKEY should never be null
select record_source, count(*) as null_payment_instrument_hkey from lnk_fintxn_instrument where PAYMENT_INSTRUMENT_HKEY is null group by 1;
-- ---- C. REFERENTIAL INTEGRITY (FK → parent hub) ---------------------------------------------
-- C1. FK1 orphan check: every FINANCIAL_TRANSACTION_HKEY must exist in HUB_FINANCIAL_TRANSACTION; 0 orphan rows expected
select l.FINTXN_INSTRUMENT_HKEY, l.FINANCIAL_TRANSACTION_HKEY, l.record_source
from lnk_fintxn_instrument l
left join hub_financial_transaction h on l.FINANCIAL_TRANSACTION_HKEY = h.FINANCIAL_TRANSACTION_HKEY
where h.FINANCIAL_TRANSACTION_HKEY is null limit 100;
-- C1 count: 0 expected
select count(*) as orphan_fintxn_count from lnk_fintxn_instrument l left join hub_financial_transaction h on l.FINANCIAL_TRANSACTION_HKEY = h.FINANCIAL_TRANSACTION_HKEY where h.FINANCIAL_TRANSACTION_HKEY is null;
-- C2. FK2 orphan check: every PAYMENT_INSTRUMENT_HKEY must exist in HUB_PAYMENT_INSTRUMENT; 0 orphan rows expected
select l.FINTXN_INSTRUMENT_HKEY, l.PAYMENT_INSTRUMENT_HKEY, l.record_source
from lnk_fintxn_instrument l
left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_HKEY
where h.PAYMENT_INSTRUMENT_HKEY is null limit 100;
-- C2 count: 0 expected
select count(*) as orphan_payment_instrument_count from lnk_fintxn_instrument l left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_HKEY where h.PAYMENT_INSTRUMENT_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_fintxn_instrument');
-- ---- D. INCREMENTAL CHECK -------------------------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct FINTXN_INSTRUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from lnk_fintxn_instrument;
-- >>> now run:  dbt run --select lnk_fintxn_instrument
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from lnk_fintxn_instrument where dbt_run_ts = (select max(dbt_run_ts) from lnk_fintxn_instrument);
-- D3. duplicate keys after the rerun: 0 rows expected
select FINTXN_INSTRUMENT_HKEY, count(*) from lnk_fintxn_instrument group by 1 having count(*) > 1;
-- D4. total rows and keys after the rerun (compare with D1; should be same if source unchanged)
select count(*) as rows_after, count(distinct FINTXN_INSTRUMENT_HKEY) as keys_after from lnk_fintxn_instrument;
