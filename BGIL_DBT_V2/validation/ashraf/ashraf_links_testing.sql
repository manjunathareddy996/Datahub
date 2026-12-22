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
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (CLAIM_HKEY)     : 
--   B3. FK2 null (PARTY_HKEY)     : 
--   C1. FK1 orphan → HUB_CLAIM    : 
--   C2. FK2 orphan → HUB_PARTY    : 
--   C3. PK check (proc)           : 
--   E1. Sat child key → link      : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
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
left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_SYSTEM_HKEY
where h.CLAIM_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_claim_count
from lnk_claim_party l
left join hub_claim h on l.CLAIM_HKEY = h.CLAIM_SYSTEM_HKEY
where h.CLAIM_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every PARTY_HKEY in the link must exist in HUB_PARTY; 0 orphan rows expected
select l.CLAIM_PARTY_HKEY, l.PARTY_HKEY, l.record_source
from lnk_claim_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_party_count
from lnk_claim_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_claim_party');
-- ---- E. SAT-CHILD KEY CHECK (lnk_claim_party only) ------------------------------------------
-- LNK_CLAIM_PARTY has one child satellite: sat_lnk_claim_party_role (keyed on CLAIM_PARTY_SYSTEM_HKEY,
-- carries CLAIM_PARTY_HKEY as an extra column). Every CLAIM_PARTY_HKEY in the sat must exist in the link.
-- E1. sat child key orphan check: 0 rows expected
select s.CLAIM_PARTY_SYSTEM_HKEY, s.CLAIM_PARTY_HKEY, s.source_system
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
--   A. Systems loaded                      : 
--   B1. Duplicate link key                 : 
--   B2. FK1 null (PARTY_HKEY)              : 
--   B3. FK2 null (DISTRIBUTION_CHANNEL_HKEY): 
--   C1. FK1 orphan → HUB_PARTY             : 
--   C2. FK2 orphan → HUB_DISTRIBUTION_CHANNEL: 
--   C3. PK check (proc)                    : 
--   D.  Incremental                        : 
--   OVERALL (PASS / FAIL)                  : 
--   Remarks                                : 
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
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_channel l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every DISTRIBUTION_CHANNEL_HKEY must exist in HUB_DISTRIBUTION_CHANNEL; 0 orphan rows expected
select l.PARTY_CHANNEL_HKEY, l.DISTRIBUTION_CHANNEL_HKEY, l.record_source
from lnk_party_channel l
left join hub_distribution_channel h on l.DISTRIBUTION_CHANNEL_HKEY = h.DISTRIBUTION_CHANNEL_SYSTEM_HKEY
where h.DISTRIBUTION_CHANNEL_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_channel_count
from lnk_party_channel l
left join hub_distribution_channel h on l.DISTRIBUTION_CHANNEL_HKEY = h.DISTRIBUTION_CHANNEL_SYSTEM_HKEY
where h.DISTRIBUTION_CHANNEL_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_party_channel');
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
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (PARTY_HKEY)     : 
--   B3. FK2 null (LOCATION_HKEY)  : 
--   C1. FK1 orphan → HUB_PARTY    : 
--   C2. FK2 orphan → HUB_LOCATION : 
--   C3. PK check (proc)           : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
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
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_location l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every LOCATION_HKEY must exist in HUB_LOCATION; 0 orphan rows expected
select l.PARTY_LOCATION_HKEY, l.LOCATION_HKEY, l.record_source
from lnk_party_location l
left join hub_location h on l.LOCATION_HKEY = h.LOCATION_SYSTEM_HKEY
where h.LOCATION_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_location_count
from lnk_party_location l
left join hub_location h on l.LOCATION_HKEY = h.LOCATION_SYSTEM_HKEY
where h.LOCATION_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_party_location');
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
--   A. Systems loaded             : 
--   B1. Duplicate link key        : 
--   B2. FK1 null (PARTY_HKEY)     : 
--   B3. FK2 null (ORG_UNIT_HKEY)  : 
--   C1. FK1 orphan → HUB_PARTY    : 
--   C2. FK2 orphan → HUB_ORG_UNIT : 
--   C3. PK check (proc)           : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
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
select l.PARTY_ORG_UNIT_HKEY, l.PARTY_HKEY, l.record_source
from lnk_party_org_unit l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_org_unit l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every ORG_UNIT_HKEY must exist in HUB_ORG_UNIT; 0 orphan rows expected
select l.PARTY_ORG_UNIT_HKEY, l.ORG_UNIT_HKEY, l.record_source
from lnk_party_org_unit l
left join hub_org_unit h on l.ORG_UNIT_HKEY = h.ORG_UNIT_SYSTEM_HKEY
where h.ORG_UNIT_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_org_unit_count
from lnk_party_org_unit l
left join hub_org_unit h on l.ORG_UNIT_HKEY = h.ORG_UNIT_SYSTEM_HKEY
where h.ORG_UNIT_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_party_org_unit');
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
--   A. Systems loaded                         : 
--   B1. Duplicate link key                    : 
--   B2. FK1 null (PARTY_HKEY)                 : 
--   B3. FK2 null (PAYMENT_INSTRUMENT_HKEY)    : 
--   C1. FK1 orphan → HUB_PARTY                : 
--   C2. FK2 orphan → HUB_PAYMENT_INSTRUMENT   : 
--   C3. PK check (proc)                       : 
--   D.  Incremental                           : 
--   OVERALL (PASS / FAIL)                     : 
--   Remarks                                   : 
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
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_payment_instrument l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every PAYMENT_INSTRUMENT_HKEY must exist in HUB_PAYMENT_INSTRUMENT; 0 orphan rows expected
select l.PARTY_PAYMENT_INSTRUMENT_HKEY, l.PAYMENT_INSTRUMENT_HKEY, l.record_source
from lnk_party_payment_instrument l
left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_SYSTEM_HKEY
where h.PAYMENT_INSTRUMENT_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_payment_instrument_count
from lnk_party_payment_instrument l
left join hub_payment_instrument h on l.PAYMENT_INSTRUMENT_HKEY = h.PAYMENT_INSTRUMENT_SYSTEM_HKEY
where h.PAYMENT_INSTRUMENT_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_party_payment_instrument');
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
--   A. Systems loaded                 : 
--   B1. Duplicate link key            : 
--   B2. FK1 null (PARTY_HKEY)         : 
--   B3. FK2 null (RELATED_PARTY_HKEY) : 
--   C1. FK1 orphan → HUB_PARTY        : 
--   C2. FK2 orphan → HUB_PARTY        : 
--   C3. PK check (proc)               : 
--   D.  Incremental                   : 
--   OVERALL (PASS / FAIL)             : 
--   Remarks                           : 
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
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_party_count
from lnk_party_relationship l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C2. FK2 orphan check (self-referential): every RELATED_PARTY_HKEY must also exist in HUB_PARTY; 0 orphan rows expected
select l.PARTY_RELATIONSHIP_HKEY, l.RELATED_PARTY_HKEY, l.record_source
from lnk_party_relationship l
left join hub_party h on l.RELATED_PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_related_party_count
from lnk_party_relationship l
left join hub_party h on l.RELATED_PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_party_relationship');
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
--   A. Systems loaded                  : 
--   B1. Duplicate link key             : 
--   B2. FK1 null (RISK_OBJECT_HKEY)    : 
--   B3. FK2 null (PARTY_HKEY)          : 
--   C1. FK1 orphan → HUB_RISK_OBJECT   : 
--   C2. FK2 orphan → HUB_PARTY         : 
--   C3. PK check (proc)                : 
--   D.  Incremental                    : 
--   OVERALL (PASS / FAIL)              : 
--   Remarks                            : 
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
left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_SYSTEM_HKEY
where h.RISK_OBJECT_SYSTEM_HKEY is null
limit 100;
-- C1 count: 0 expected
select count(*) as orphan_risk_object_count
from lnk_risk_object_party l
left join hub_risk_object h on l.RISK_OBJECT_HKEY = h.RISK_OBJECT_SYSTEM_HKEY
where h.RISK_OBJECT_SYSTEM_HKEY is null;
-- C2. FK2 orphan check: every PARTY_HKEY must exist in HUB_PARTY; 0 orphan rows expected
select l.RISK_OBJECT_PARTY_HKEY, l.PARTY_HKEY, l.record_source
from lnk_risk_object_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null
limit 100;
-- C2 count: 0 expected
select count(*) as orphan_party_count
from lnk_risk_object_party l
left join hub_party h on l.PARTY_HKEY = h.PARTY_SYSTEM_HKEY
where h.PARTY_SYSTEM_HKEY is null;
-- C3. PK check (procedure): PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('lnk_risk_object_party');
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
