-- Validation script (manju): 6 links (claim_payment_instrument, claim_policy, fintxn_claim, quote_proposal, risk_object_document, claim_location).
-- Same checks as link_checks_manju.sql. Run each block top to bottom in the Snowflake worksheet. Expected result is in each comment.
-- A link holds ONE row per link key (<LINK>_HKEY) with its leg hash keys. Checks per link:
--    1 rows per system                 2 duplicate link key              3 NULL link key / NULL leg
--    4 one link key -> one leg pair    5 one leg pair -> one link key (key built in a different order in some source)
--    6 every leg in its hub (orphans)  7 every stg2 key loaded           8 stg2 rows dropped for a NULL key
--    9 link not empty                 10 LOAD_DATETIME / RECORD_SOURCE filled, RECORD_SOURCE = OPUS / MAXIMUS
--   11 hash keys are 16-byte MD5      12 link key recomputed from its NK in every stg2 source
--   13 orphans: link loaded after the hub's last run (timing gap, fixed by a hub rerun) vs. real missing keys
--   14-15 incremental before / after rerun
--   H1-H6 hub -> link -> hub (end to end through both hubs):
--     H1 business-key round trip sample   H2 hub coverage (how many hub keys take part in the link)
--     H3 fan-out per leg key               H4 link system vs hub system of each leg
--     H5 link first seen before its hub key  H6 stg2 business-key pairs all reachable via hub -> link -> hub
-- Hash recomputation (12) uses the project's AutomateDV defaults: MD5, UPPER(TRIM(...)), NULLIF '' -> NULL.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;
-- ====================================================================================================
-- 01. lnk_claim_payment_instrument    key: CLAIM_PAYMENT_INSTRUMENT_HKEY    legs: CLAIM_HKEY -> HUB_CLAIM, PAYMENT_INSTRUMENT_HKEY -> HUB_PAYMENT_INSTRUMENT    sources: 1
-- ====================================================================================================
select * from LNK_CLAIM_PAYMENT_INSTRUMENT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_PAYMENT_INSTRUMENT_HKEY) as keys_ from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1;
-- 2. duplicate link key: 0 rows expected
select CLAIM_PAYMENT_INSTRUMENT_HKEY, count(*) from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_CLAIM_PAYMENT_INSTRUMENT where CLAIM_PAYMENT_INSTRUMENT_HKEY is null or CLAIM_HKEY is null or PAYMENT_INSTRUMENT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select CLAIM_PAYMENT_INSTRUMENT_HKEY, count(distinct CLAIM_HKEY, PAYMENT_INSTRUMENT_HKEY) as combos from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1 having count(distinct CLAIM_HKEY, PAYMENT_INSTRUMENT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select CLAIM_HKEY, PAYMENT_INSTRUMENT_HKEY, count(distinct CLAIM_PAYMENT_INSTRUMENT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1, 2 having count(distinct CLAIM_PAYMENT_INSTRUMENT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.CLAIM_HKEY is null then l.CLAIM_HKEY end) as claim_hkey_not_in_hub_claim,
       count(distinct case when h2.PAYMENT_INSTRUMENT_HKEY is null then l.PAYMENT_INSTRUMENT_HKEY end) as payment_instrument_hkey_not_in_hub_payment_instrument
  from LNK_CLAIM_PAYMENT_INSTRUMENT l
  left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_PAYMENT_INSTRUMENT h2 on h2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.CLAIM_PAYMENT_INSTRUMENT_HKEY, iff(h1.CLAIM_HKEY is null, 'CLAIM_HKEY not in HUB_CLAIM', 'PAYMENT_INSTRUMENT_HKEY not in HUB_PAYMENT_INSTRUMENT') as why, l.load_datetime
  from LNK_CLAIM_PAYMENT_INSTRUMENT l left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY left join HUB_PAYMENT_INSTRUMENT h2 on h2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY
 where h1.CLAIM_HKEY is null or h2.PAYMENT_INSTRUMENT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__claim_payment_instrument' as stg2, count(distinct s.CLAIM_PAYMENT_INSTRUMENT_HKEY) as stg2_keys, count(distinct case when l.CLAIM_PAYMENT_INSTRUMENT_HKEY is null then s.CLAIM_PAYMENT_INSTRUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__CLAIM_PAYMENT_INSTRUMENT s left join LNK_CLAIM_PAYMENT_INSTRUMENT l on l.CLAIM_PAYMENT_INSTRUMENT_HKEY = s.CLAIM_PAYMENT_INSTRUMENT_HKEY where s.CLAIM_PAYMENT_INSTRUMENT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__claim_payment_instrument' as stg2, count(*) as rows_, count_if(CLAIM_PAYMENT_INSTRUMENT_HKEY is null) as null_link_key, count_if(CLAIM_HKEY is null) as null_claim_hkey, count_if(PAYMENT_INSTRUMENT_HKEY is null) as null_payment_instrument_hkey
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__CLAIM_PAYMENT_INSTRUMENT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_CLAIM_PAYMENT_INSTRUMENT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_CLAIM_PAYMENT_INSTRUMENT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(CLAIM_PAYMENT_INSTRUMENT_HKEY) <> 16) as bad_claim_payment_instrument_hkey, count_if(length(CLAIM_HKEY) <> 16) as bad_claim_hkey,
       count_if(length(PAYMENT_INSTRUMENT_HKEY) <> 16) as bad_payment_instrument_hkey from LNK_CLAIM_PAYMENT_INSTRUMENT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__claim_payment_instrument' as stg2, count(*) as keyed_rows,
       count_if(CLAIM_PAYMENT_INSTRUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(CLAIM_PAYMENT_INSTRUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__CLAIM_PAYMENT_INSTRUMENT where CLAIM_PAYMENT_INSTRUMENT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_CLAIM) as h1_last, (select max(dbt_run_ts) from HUB_PAYMENT_INSTRUMENT) as h2_last)
select count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts >  hr.h1_last) as claim_hkey_timing_gap,
       count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts <= hr.h1_last) as claim_hkey_real_missing,
       count_if(x2.PAYMENT_INSTRUMENT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as payment_instrument_hkey_timing_gap,
       count_if(x2.PAYMENT_INSTRUMENT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as payment_instrument_hkey_real_missing
  from LNK_CLAIM_PAYMENT_INSTRUMENT l cross join hr
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_CLAIM -> LNK_CLAIM_PAYMENT_INSTRUMENT -> HUB_PAYMENT_INSTRUMENT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as claim_bk, x2.parent_bk as payment_instrument_bk, l.load_datetime
  from LNK_CLAIM_PAYMENT_INSTRUMENT l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_CLAIM' as hub, x.record_source, count(*) as hub_keys, count(k.CLAIM_HKEY) as keys_in_link,
       round(100 * count(k.CLAIM_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_CLAIM x left join (select distinct CLAIM_HKEY from LNK_CLAIM_PAYMENT_INSTRUMENT) k on k.CLAIM_HKEY = x.CLAIM_HKEY group by 1, 2
union all
select 'HUB_PAYMENT_INSTRUMENT', x.record_source, count(*), count(k.PAYMENT_INSTRUMENT_HKEY), round(100 * count(k.PAYMENT_INSTRUMENT_HKEY) / nullif(count(*), 0), 2)
  from HUB_PAYMENT_INSTRUMENT x left join (select distinct PAYMENT_INSTRUMENT_HKEY from LNK_CLAIM_PAYMENT_INSTRUMENT) k on k.PAYMENT_INSTRUMENT_HKEY = x.PAYMENT_INSTRUMENT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many payment_instrument keys per claim key and the reverse (information; check max_fan_out is plausible)
select 'claim -> payment_instrument' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select CLAIM_HKEY, count(distinct PAYMENT_INSTRUMENT_HKEY) as n from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1)
union all
select 'payment_instrument -> claim', count(*), avg(n), max(n)
  from (select PAYMENT_INSTRUMENT_HKEY, count(distinct CLAIM_HKEY) as n from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1);
--     top 10 claim keys by fan-out (to trace an implausible max)
select x1.parent_bk as claim_bk, count(distinct l.PAYMENT_INSTRUMENT_HKEY) as payment_instrument_keys
  from LNK_CLAIM_PAYMENT_INSTRUMENT l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as claim_hub_system, x2.record_source as payment_instrument_hub_system, count(*) as rows_
  from LNK_CLAIM_PAYMENT_INSTRUMENT l
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_claim_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_payment_instrument_hub
  from LNK_CLAIM_PAYMENT_INSTRUMENT l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_CLAIM -> LNK_CLAIM_PAYMENT_INSTRUMENT -> HUB_PAYMENT_INSTRUMENT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_CLAIM_PAYMENT_INSTRUMENT l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = l.PAYMENT_INSTRUMENT_HKEY)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__claim_payment_instrument' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__CLAIM_PAYMENT_INSTRUMENT s
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = s.CLAIM_HKEY
  join HUB_PAYMENT_INSTRUMENT x2 on x2.PAYMENT_INSTRUMENT_HKEY = s.PAYMENT_INSTRUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_PAYMENT_INSTRUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CLAIM_PAYMENT_INSTRUMENT;
-- >>> now run:  dbt run --select lnk_claim_payment_instrument
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_CLAIM_PAYMENT_INSTRUMENT where dbt_run_ts = (select max(dbt_run_ts) from LNK_CLAIM_PAYMENT_INSTRUMENT);
--    duplicates after rerun: 0 rows expected
select CLAIM_PAYMENT_INSTRUMENT_HKEY, count(*) from LNK_CLAIM_PAYMENT_INSTRUMENT group by 1 having count(*) > 1;
-- ====================================================================================================
-- 02. lnk_claim_policy    key: CLAIM_POLICY_HKEY    legs: CLAIM_HKEY -> HUB_CLAIM, POLICY_HKEY -> HUB_POLICY    sources: 1
-- ====================================================================================================
select * from LNK_CLAIM_POLICY limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_POLICY_HKEY) as keys_ from LNK_CLAIM_POLICY group by 1;
-- 2. duplicate link key: 0 rows expected
select CLAIM_POLICY_HKEY, count(*) from LNK_CLAIM_POLICY group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_CLAIM_POLICY where CLAIM_POLICY_HKEY is null or CLAIM_HKEY is null or POLICY_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select CLAIM_POLICY_HKEY, count(distinct CLAIM_HKEY, POLICY_HKEY) as combos from LNK_CLAIM_POLICY group by 1 having count(distinct CLAIM_HKEY, POLICY_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select CLAIM_HKEY, POLICY_HKEY, count(distinct CLAIM_POLICY_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_CLAIM_POLICY group by 1, 2 having count(distinct CLAIM_POLICY_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.CLAIM_HKEY is null then l.CLAIM_HKEY end) as claim_hkey_not_in_hub_claim,
       count(distinct case when h2.POLICY_HKEY is null then l.POLICY_HKEY end) as policy_hkey_not_in_hub_policy
  from LNK_CLAIM_POLICY l
  left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_POLICY h2 on h2.POLICY_HKEY = l.POLICY_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.CLAIM_POLICY_HKEY, iff(h1.CLAIM_HKEY is null, 'CLAIM_HKEY not in HUB_CLAIM', 'POLICY_HKEY not in HUB_POLICY') as why, l.load_datetime
  from LNK_CLAIM_POLICY l left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY left join HUB_POLICY h2 on h2.POLICY_HKEY = l.POLICY_HKEY
 where h1.CLAIM_HKEY is null or h2.POLICY_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mt_lnk__clm_clmd__claim_policy' as stg2, count(distinct s.CLAIM_POLICY_HKEY) as stg2_keys, count(distinct case when l.CLAIM_POLICY_HKEY is null then s.CLAIM_POLICY_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD__CLAIM_POLICY s left join LNK_CLAIM_POLICY l on l.CLAIM_POLICY_HKEY = s.CLAIM_POLICY_HKEY where s.CLAIM_POLICY_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mt_lnk__clm_clmd__claim_policy' as stg2, count(*) as rows_, count_if(CLAIM_POLICY_HKEY is null) as null_link_key, count_if(CLAIM_HKEY is null) as null_claim_hkey, count_if(POLICY_HKEY is null) as null_policy_hkey
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD__CLAIM_POLICY;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_CLAIM_POLICY;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_CLAIM_POLICY;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(CLAIM_POLICY_HKEY) <> 16) as bad_claim_policy_hkey, count_if(length(CLAIM_HKEY) <> 16) as bad_claim_hkey,
       count_if(length(POLICY_HKEY) <> 16) as bad_policy_hkey from LNK_CLAIM_POLICY;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mt_lnk__clm_clmd__claim_policy' as stg2, count(*) as keyed_rows,
       count_if(CLAIM_POLICY_HKEY <> md5_binary(nullif(upper(trim(cast(CLAIM_POLICY_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD__CLAIM_POLICY where CLAIM_POLICY_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_CLAIM) as h1_last, (select max(dbt_run_ts) from HUB_POLICY) as h2_last)
select count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts >  hr.h1_last) as claim_hkey_timing_gap,
       count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts <= hr.h1_last) as claim_hkey_real_missing,
       count_if(x2.POLICY_HKEY is null and l.dbt_run_ts >  hr.h2_last) as policy_hkey_timing_gap,
       count_if(x2.POLICY_HKEY is null and l.dbt_run_ts <= hr.h2_last) as policy_hkey_real_missing
  from LNK_CLAIM_POLICY l cross join hr
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_POLICY x2 on x2.POLICY_HKEY = l.POLICY_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_CLAIM -> LNK_CLAIM_POLICY -> HUB_POLICY) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as claim_bk, x2.parent_bk as policy_bk, l.load_datetime
  from LNK_CLAIM_POLICY l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_POLICY x2 on x2.POLICY_HKEY = l.POLICY_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_CLAIM' as hub, x.record_source, count(*) as hub_keys, count(k.CLAIM_HKEY) as keys_in_link,
       round(100 * count(k.CLAIM_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_CLAIM x left join (select distinct CLAIM_HKEY from LNK_CLAIM_POLICY) k on k.CLAIM_HKEY = x.CLAIM_HKEY group by 1, 2
union all
select 'HUB_POLICY', x.record_source, count(*), count(k.POLICY_HKEY), round(100 * count(k.POLICY_HKEY) / nullif(count(*), 0), 2)
  from HUB_POLICY x left join (select distinct POLICY_HKEY from LNK_CLAIM_POLICY) k on k.POLICY_HKEY = x.POLICY_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many policy keys per claim key and the reverse (information; check max_fan_out is plausible)
select 'claim -> policy' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select CLAIM_HKEY, count(distinct POLICY_HKEY) as n from LNK_CLAIM_POLICY group by 1)
union all
select 'policy -> claim', count(*), avg(n), max(n)
  from (select POLICY_HKEY, count(distinct CLAIM_HKEY) as n from LNK_CLAIM_POLICY group by 1);
--     top 10 claim keys by fan-out (to trace an implausible max)
select x1.parent_bk as claim_bk, count(distinct l.POLICY_HKEY) as policy_keys
  from LNK_CLAIM_POLICY l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as claim_hub_system, x2.record_source as policy_hub_system, count(*) as rows_
  from LNK_CLAIM_POLICY l
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_POLICY x2 on x2.POLICY_HKEY = l.POLICY_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_claim_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_policy_hub
  from LNK_CLAIM_POLICY l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_POLICY x2 on x2.POLICY_HKEY = l.POLICY_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_CLAIM -> LNK_CLAIM_POLICY -> HUB_POLICY;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_CLAIM_POLICY l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY join HUB_POLICY x2 on x2.POLICY_HKEY = l.POLICY_HKEY)
select 'stg2_mt_lnk__clm_clmd__claim_policy' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD__CLAIM_POLICY s
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = s.CLAIM_HKEY
  join HUB_POLICY x2 on x2.POLICY_HKEY = s.POLICY_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_POLICY_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CLAIM_POLICY;
-- >>> now run:  dbt run --select lnk_claim_policy
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_CLAIM_POLICY where dbt_run_ts = (select max(dbt_run_ts) from LNK_CLAIM_POLICY);
--    duplicates after rerun: 0 rows expected
select CLAIM_POLICY_HKEY, count(*) from LNK_CLAIM_POLICY group by 1 having count(*) > 1;
-- ====================================================================================================
-- 03. lnk_fintxn_claim    key: FINTXN_CLAIM_HKEY    legs: FINANCIAL_TRANSACTION_HKEY -> HUB_FINANCIAL_TRANSACTION, CLAIM_HKEY -> HUB_CLAIM    sources: 1
-- ====================================================================================================
select * from LNK_FINTXN_CLAIM limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct FINTXN_CLAIM_HKEY) as keys_ from LNK_FINTXN_CLAIM group by 1;
-- 2. duplicate link key: 0 rows expected
select FINTXN_CLAIM_HKEY, count(*) from LNK_FINTXN_CLAIM group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_FINTXN_CLAIM where FINTXN_CLAIM_HKEY is null or FINANCIAL_TRANSACTION_HKEY is null or CLAIM_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select FINTXN_CLAIM_HKEY, count(distinct FINANCIAL_TRANSACTION_HKEY, CLAIM_HKEY) as combos from LNK_FINTXN_CLAIM group by 1 having count(distinct FINANCIAL_TRANSACTION_HKEY, CLAIM_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select FINANCIAL_TRANSACTION_HKEY, CLAIM_HKEY, count(distinct FINTXN_CLAIM_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_FINTXN_CLAIM group by 1, 2 having count(distinct FINTXN_CLAIM_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.FINANCIAL_TRANSACTION_HKEY is null then l.FINANCIAL_TRANSACTION_HKEY end) as financial_transaction_hkey_not_in_hub_financial_transaction,
       count(distinct case when h2.CLAIM_HKEY is null then l.CLAIM_HKEY end) as claim_hkey_not_in_hub_claim
  from LNK_FINTXN_CLAIM l
  left join HUB_FINANCIAL_TRANSACTION h1 on h1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
  left join HUB_CLAIM h2 on h2.CLAIM_HKEY = l.CLAIM_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.FINTXN_CLAIM_HKEY, iff(h1.FINANCIAL_TRANSACTION_HKEY is null, 'FINANCIAL_TRANSACTION_HKEY not in HUB_FINANCIAL_TRANSACTION', 'CLAIM_HKEY not in HUB_CLAIM') as why, l.load_datetime
  from LNK_FINTXN_CLAIM l left join HUB_FINANCIAL_TRANSACTION h1 on h1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY left join HUB_CLAIM h2 on h2.CLAIM_HKEY = l.CLAIM_HKEY
 where h1.FINANCIAL_TRANSACTION_HKEY is null or h2.CLAIM_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__fintxn_claim' as stg2, count(distinct s.FINTXN_CLAIM_HKEY) as stg2_keys, count(distinct case when l.FINTXN_CLAIM_HKEY is null then s.FINTXN_CLAIM_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__FINTXN_CLAIM s left join LNK_FINTXN_CLAIM l on l.FINTXN_CLAIM_HKEY = s.FINTXN_CLAIM_HKEY where s.FINTXN_CLAIM_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__fintxn_claim' as stg2, count(*) as rows_, count_if(FINTXN_CLAIM_HKEY is null) as null_link_key, count_if(FINANCIAL_TRANSACTION_HKEY is null) as null_financial_transaction_hkey, count_if(CLAIM_HKEY is null) as null_claim_hkey
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__FINTXN_CLAIM;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_FINTXN_CLAIM;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_FINTXN_CLAIM;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(FINTXN_CLAIM_HKEY) <> 16) as bad_fintxn_claim_hkey, count_if(length(FINANCIAL_TRANSACTION_HKEY) <> 16) as bad_financial_transaction_hkey,
       count_if(length(CLAIM_HKEY) <> 16) as bad_claim_hkey from LNK_FINTXN_CLAIM;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__fintxn_claim' as stg2, count(*) as keyed_rows,
       count_if(FINTXN_CLAIM_HKEY <> md5_binary(nullif(upper(trim(cast(FINTXN_CLAIM_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__FINTXN_CLAIM where FINTXN_CLAIM_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_FINANCIAL_TRANSACTION) as h1_last, (select max(dbt_run_ts) from HUB_CLAIM) as h2_last)
select count_if(x1.FINANCIAL_TRANSACTION_HKEY is null and l.dbt_run_ts >  hr.h1_last) as financial_transaction_hkey_timing_gap,
       count_if(x1.FINANCIAL_TRANSACTION_HKEY is null and l.dbt_run_ts <= hr.h1_last) as financial_transaction_hkey_real_missing,
       count_if(x2.CLAIM_HKEY is null and l.dbt_run_ts >  hr.h2_last) as claim_hkey_timing_gap,
       count_if(x2.CLAIM_HKEY is null and l.dbt_run_ts <= hr.h2_last) as claim_hkey_real_missing
  from LNK_FINTXN_CLAIM l cross join hr
  left join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
  left join HUB_CLAIM x2 on x2.CLAIM_HKEY = l.CLAIM_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_FINANCIAL_TRANSACTION -> LNK_FINTXN_CLAIM -> HUB_CLAIM) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as financial_transaction_bk, x2.parent_bk as claim_bk, l.load_datetime
  from LNK_FINTXN_CLAIM l
  join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
  join HUB_CLAIM x2 on x2.CLAIM_HKEY = l.CLAIM_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_FINANCIAL_TRANSACTION' as hub, x.record_source, count(*) as hub_keys, count(k.FINANCIAL_TRANSACTION_HKEY) as keys_in_link,
       round(100 * count(k.FINANCIAL_TRANSACTION_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_FINANCIAL_TRANSACTION x left join (select distinct FINANCIAL_TRANSACTION_HKEY from LNK_FINTXN_CLAIM) k on k.FINANCIAL_TRANSACTION_HKEY = x.FINANCIAL_TRANSACTION_HKEY group by 1, 2
union all
select 'HUB_CLAIM', x.record_source, count(*), count(k.CLAIM_HKEY), round(100 * count(k.CLAIM_HKEY) / nullif(count(*), 0), 2)
  from HUB_CLAIM x left join (select distinct CLAIM_HKEY from LNK_FINTXN_CLAIM) k on k.CLAIM_HKEY = x.CLAIM_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many claim keys per financial_transaction key and the reverse (information; check max_fan_out is plausible)
select 'financial_transaction -> claim' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select FINANCIAL_TRANSACTION_HKEY, count(distinct CLAIM_HKEY) as n from LNK_FINTXN_CLAIM group by 1)
union all
select 'claim -> financial_transaction', count(*), avg(n), max(n)
  from (select CLAIM_HKEY, count(distinct FINANCIAL_TRANSACTION_HKEY) as n from LNK_FINTXN_CLAIM group by 1);
--     top 10 financial_transaction keys by fan-out (to trace an implausible max)
select x1.parent_bk as financial_transaction_bk, count(distinct l.CLAIM_HKEY) as claim_keys
  from LNK_FINTXN_CLAIM l join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as financial_transaction_hub_system, x2.record_source as claim_hub_system, count(*) as rows_
  from LNK_FINTXN_CLAIM l
  left join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
  left join HUB_CLAIM x2 on x2.CLAIM_HKEY = l.CLAIM_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_financial_transaction_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_claim_hub
  from LNK_FINTXN_CLAIM l
  join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY
  join HUB_CLAIM x2 on x2.CLAIM_HKEY = l.CLAIM_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_FINANCIAL_TRANSACTION -> LNK_FINTXN_CLAIM -> HUB_CLAIM;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_FINTXN_CLAIM l join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = l.FINANCIAL_TRANSACTION_HKEY join HUB_CLAIM x2 on x2.CLAIM_HKEY = l.CLAIM_HKEY)
select 'stg2_mt_lnk__clm_clmd_clmpay_payp_pv__fintxn_claim' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMPAY_PAYP_PV__FINTXN_CLAIM s
  join HUB_FINANCIAL_TRANSACTION x1 on x1.FINANCIAL_TRANSACTION_HKEY = s.FINANCIAL_TRANSACTION_HKEY
  join HUB_CLAIM x2 on x2.CLAIM_HKEY = s.CLAIM_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct FINTXN_CLAIM_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_FINTXN_CLAIM;
-- >>> now run:  dbt run --select lnk_fintxn_claim
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_FINTXN_CLAIM where dbt_run_ts = (select max(dbt_run_ts) from LNK_FINTXN_CLAIM);
--    duplicates after rerun: 0 rows expected
select FINTXN_CLAIM_HKEY, count(*) from LNK_FINTXN_CLAIM group by 1 having count(*) > 1;
-- ====================================================================================================
-- 04. lnk_quote_proposal    key: QUOTE_PROPOSAL_HKEY    legs: QUOTE_HKEY -> HUB_QUOTE, PROPOSAL_HKEY -> HUB_PROPOSAL    sources: 1
-- ====================================================================================================
select * from LNK_QUOTE_PROPOSAL limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct QUOTE_PROPOSAL_HKEY) as keys_ from LNK_QUOTE_PROPOSAL group by 1;
-- 2. duplicate link key: 0 rows expected
select QUOTE_PROPOSAL_HKEY, count(*) from LNK_QUOTE_PROPOSAL group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_QUOTE_PROPOSAL where QUOTE_PROPOSAL_HKEY is null or QUOTE_HKEY is null or PROPOSAL_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select QUOTE_PROPOSAL_HKEY, count(distinct QUOTE_HKEY, PROPOSAL_HKEY) as combos from LNK_QUOTE_PROPOSAL group by 1 having count(distinct QUOTE_HKEY, PROPOSAL_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select QUOTE_HKEY, PROPOSAL_HKEY, count(distinct QUOTE_PROPOSAL_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_QUOTE_PROPOSAL group by 1, 2 having count(distinct QUOTE_PROPOSAL_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.QUOTE_HKEY is null then l.QUOTE_HKEY end) as quote_hkey_not_in_hub_quote,
       count(distinct case when h2.PROPOSAL_HKEY is null then l.PROPOSAL_HKEY end) as proposal_hkey_not_in_hub_proposal
  from LNK_QUOTE_PROPOSAL l
  left join HUB_QUOTE h1 on h1.QUOTE_HKEY = l.QUOTE_HKEY
  left join HUB_PROPOSAL h2 on h2.PROPOSAL_HKEY = l.PROPOSAL_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.QUOTE_PROPOSAL_HKEY, iff(h1.QUOTE_HKEY is null, 'QUOTE_HKEY not in HUB_QUOTE', 'PROPOSAL_HKEY not in HUB_PROPOSAL') as why, l.load_datetime
  from LNK_QUOTE_PROPOSAL l left join HUB_QUOTE h1 on h1.QUOTE_HKEY = l.QUOTE_HKEY left join HUB_PROPOSAL h2 on h2.PROPOSAL_HKEY = l.PROPOSAL_HKEY
 where h1.QUOTE_HKEY is null or h2.PROPOSAL_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__quote_proposal' as stg2, count(distinct s.QUOTE_PROPOSAL_HKEY) as stg2_keys, count(distinct case when l.QUOTE_PROPOSAL_HKEY is null then s.QUOTE_PROPOSAL_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__QUOTE_PROPOSAL s left join LNK_QUOTE_PROPOSAL l on l.QUOTE_PROPOSAL_HKEY = s.QUOTE_PROPOSAL_HKEY where s.QUOTE_PROPOSAL_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__quote_proposal' as stg2, count(*) as rows_, count_if(QUOTE_PROPOSAL_HKEY is null) as null_link_key, count_if(QUOTE_HKEY is null) as null_quote_hkey, count_if(PROPOSAL_HKEY is null) as null_proposal_hkey
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__QUOTE_PROPOSAL;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_QUOTE_PROPOSAL;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_QUOTE_PROPOSAL;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(QUOTE_PROPOSAL_HKEY) <> 16) as bad_quote_proposal_hkey, count_if(length(QUOTE_HKEY) <> 16) as bad_quote_hkey,
       count_if(length(PROPOSAL_HKEY) <> 16) as bad_proposal_hkey from LNK_QUOTE_PROPOSAL;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__quote_proposal' as stg2, count(*) as keyed_rows,
       count_if(QUOTE_PROPOSAL_HKEY <> md5_binary(nullif(upper(trim(cast(QUOTE_PROPOSAL_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__QUOTE_PROPOSAL where QUOTE_PROPOSAL_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_QUOTE) as h1_last, (select max(dbt_run_ts) from HUB_PROPOSAL) as h2_last)
select count_if(x1.QUOTE_HKEY is null and l.dbt_run_ts >  hr.h1_last) as quote_hkey_timing_gap,
       count_if(x1.QUOTE_HKEY is null and l.dbt_run_ts <= hr.h1_last) as quote_hkey_real_missing,
       count_if(x2.PROPOSAL_HKEY is null and l.dbt_run_ts >  hr.h2_last) as proposal_hkey_timing_gap,
       count_if(x2.PROPOSAL_HKEY is null and l.dbt_run_ts <= hr.h2_last) as proposal_hkey_real_missing
  from LNK_QUOTE_PROPOSAL l cross join hr
  left join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY
  left join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = l.PROPOSAL_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_QUOTE -> LNK_QUOTE_PROPOSAL -> HUB_PROPOSAL) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as quote_bk, x2.parent_bk as proposal_bk, l.load_datetime
  from LNK_QUOTE_PROPOSAL l
  join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY
  join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = l.PROPOSAL_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_QUOTE' as hub, x.record_source, count(*) as hub_keys, count(k.QUOTE_HKEY) as keys_in_link,
       round(100 * count(k.QUOTE_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_QUOTE x left join (select distinct QUOTE_HKEY from LNK_QUOTE_PROPOSAL) k on k.QUOTE_HKEY = x.QUOTE_HKEY group by 1, 2
union all
select 'HUB_PROPOSAL', x.record_source, count(*), count(k.PROPOSAL_HKEY), round(100 * count(k.PROPOSAL_HKEY) / nullif(count(*), 0), 2)
  from HUB_PROPOSAL x left join (select distinct PROPOSAL_HKEY from LNK_QUOTE_PROPOSAL) k on k.PROPOSAL_HKEY = x.PROPOSAL_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many proposal keys per quote key and the reverse (information; check max_fan_out is plausible)
select 'quote -> proposal' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select QUOTE_HKEY, count(distinct PROPOSAL_HKEY) as n from LNK_QUOTE_PROPOSAL group by 1)
union all
select 'proposal -> quote', count(*), avg(n), max(n)
  from (select PROPOSAL_HKEY, count(distinct QUOTE_HKEY) as n from LNK_QUOTE_PROPOSAL group by 1);
--     top 10 quote keys by fan-out (to trace an implausible max)
select x1.parent_bk as quote_bk, count(distinct l.PROPOSAL_HKEY) as proposal_keys
  from LNK_QUOTE_PROPOSAL l join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as quote_hub_system, x2.record_source as proposal_hub_system, count(*) as rows_
  from LNK_QUOTE_PROPOSAL l
  left join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY
  left join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = l.PROPOSAL_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_quote_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_proposal_hub
  from LNK_QUOTE_PROPOSAL l
  join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY
  join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = l.PROPOSAL_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_QUOTE -> LNK_QUOTE_PROPOSAL -> HUB_PROPOSAL;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_QUOTE_PROPOSAL l join HUB_QUOTE x1 on x1.QUOTE_HKEY = l.QUOTE_HKEY join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = l.PROPOSAL_HKEY)
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__quote_proposal' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__QUOTE_PROPOSAL s
  join HUB_QUOTE x1 on x1.QUOTE_HKEY = s.QUOTE_HKEY
  join HUB_PROPOSAL x2 on x2.PROPOSAL_HKEY = s.PROPOSAL_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_PROPOSAL_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_QUOTE_PROPOSAL;
-- >>> now run:  dbt run --select lnk_quote_proposal
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_QUOTE_PROPOSAL where dbt_run_ts = (select max(dbt_run_ts) from LNK_QUOTE_PROPOSAL);
--    duplicates after rerun: 0 rows expected
select QUOTE_PROPOSAL_HKEY, count(*) from LNK_QUOTE_PROPOSAL group by 1 having count(*) > 1;
-- ====================================================================================================
-- 05. lnk_risk_object_document    key: RISK_OBJECT_DOCUMENT_HKEY    legs: RISK_OBJECT_HKEY -> HUB_RISK_OBJECT, DOCUMENT_HKEY -> HUB_DOCUMENT    sources: 1
-- ====================================================================================================
select * from LNK_RISK_OBJECT_DOCUMENT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct RISK_OBJECT_DOCUMENT_HKEY) as keys_ from LNK_RISK_OBJECT_DOCUMENT group by 1;
-- 2. duplicate link key: 0 rows expected
select RISK_OBJECT_DOCUMENT_HKEY, count(*) from LNK_RISK_OBJECT_DOCUMENT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_RISK_OBJECT_DOCUMENT where RISK_OBJECT_DOCUMENT_HKEY is null or RISK_OBJECT_HKEY is null or DOCUMENT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select RISK_OBJECT_DOCUMENT_HKEY, count(distinct RISK_OBJECT_HKEY, DOCUMENT_HKEY) as combos from LNK_RISK_OBJECT_DOCUMENT group by 1 having count(distinct RISK_OBJECT_HKEY, DOCUMENT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select RISK_OBJECT_HKEY, DOCUMENT_HKEY, count(distinct RISK_OBJECT_DOCUMENT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_RISK_OBJECT_DOCUMENT group by 1, 2 having count(distinct RISK_OBJECT_DOCUMENT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.RISK_OBJECT_HKEY is null then l.RISK_OBJECT_HKEY end) as risk_object_hkey_not_in_hub_risk_object,
       count(distinct case when h2.DOCUMENT_HKEY is null then l.DOCUMENT_HKEY end) as document_hkey_not_in_hub_document
  from LNK_RISK_OBJECT_DOCUMENT l
  left join HUB_RISK_OBJECT h1 on h1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
  left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.RISK_OBJECT_DOCUMENT_HKEY, iff(h1.RISK_OBJECT_HKEY is null, 'RISK_OBJECT_HKEY not in HUB_RISK_OBJECT', 'DOCUMENT_HKEY not in HUB_DOCUMENT') as why, l.load_datetime
  from LNK_RISK_OBJECT_DOCUMENT l left join HUB_RISK_OBJECT h1 on h1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 where h1.RISK_OBJECT_HKEY is null or h2.DOCUMENT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mt_lnk__uwr_qpd_rskl__risk_object_document' as stg2, count(distinct s.RISK_OBJECT_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.RISK_OBJECT_DOCUMENT_HKEY is null then s.RISK_OBJECT_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_RSKL__RISK_OBJECT_DOCUMENT s left join LNK_RISK_OBJECT_DOCUMENT l on l.RISK_OBJECT_DOCUMENT_HKEY = s.RISK_OBJECT_DOCUMENT_HKEY where s.RISK_OBJECT_DOCUMENT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mt_lnk__uwr_qpd_rskl__risk_object_document' as stg2, count(*) as rows_, count_if(RISK_OBJECT_DOCUMENT_HKEY is null) as null_link_key, count_if(RISK_OBJECT_HKEY is null) as null_risk_object_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_RSKL__RISK_OBJECT_DOCUMENT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_RISK_OBJECT_DOCUMENT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_RISK_OBJECT_DOCUMENT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(RISK_OBJECT_DOCUMENT_HKEY) <> 16) as bad_risk_object_document_hkey, count_if(length(RISK_OBJECT_HKEY) <> 16) as bad_risk_object_hkey,
       count_if(length(DOCUMENT_HKEY) <> 16) as bad_document_hkey from LNK_RISK_OBJECT_DOCUMENT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mt_lnk__uwr_qpd_rskl__risk_object_document' as stg2, count(*) as keyed_rows,
       count_if(RISK_OBJECT_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(RISK_OBJECT_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_RSKL__RISK_OBJECT_DOCUMENT where RISK_OBJECT_DOCUMENT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_RISK_OBJECT) as h1_last, (select max(dbt_run_ts) from HUB_DOCUMENT) as h2_last)
select count_if(x1.RISK_OBJECT_HKEY is null and l.dbt_run_ts >  hr.h1_last) as risk_object_hkey_timing_gap,
       count_if(x1.RISK_OBJECT_HKEY is null and l.dbt_run_ts <= hr.h1_last) as risk_object_hkey_real_missing,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as document_hkey_timing_gap,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as document_hkey_real_missing
  from LNK_RISK_OBJECT_DOCUMENT l cross join hr
  left join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_RISK_OBJECT -> LNK_RISK_OBJECT_DOCUMENT -> HUB_DOCUMENT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as risk_object_bk, x2.parent_bk as document_bk, l.load_datetime
  from LNK_RISK_OBJECT_DOCUMENT l
  join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_RISK_OBJECT' as hub, x.record_source, count(*) as hub_keys, count(k.RISK_OBJECT_HKEY) as keys_in_link,
       round(100 * count(k.RISK_OBJECT_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_RISK_OBJECT x left join (select distinct RISK_OBJECT_HKEY from LNK_RISK_OBJECT_DOCUMENT) k on k.RISK_OBJECT_HKEY = x.RISK_OBJECT_HKEY group by 1, 2
union all
select 'HUB_DOCUMENT', x.record_source, count(*), count(k.DOCUMENT_HKEY), round(100 * count(k.DOCUMENT_HKEY) / nullif(count(*), 0), 2)
  from HUB_DOCUMENT x left join (select distinct DOCUMENT_HKEY from LNK_RISK_OBJECT_DOCUMENT) k on k.DOCUMENT_HKEY = x.DOCUMENT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many document keys per risk_object key and the reverse (information; check max_fan_out is plausible)
select 'risk_object -> document' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select RISK_OBJECT_HKEY, count(distinct DOCUMENT_HKEY) as n from LNK_RISK_OBJECT_DOCUMENT group by 1)
union all
select 'document -> risk_object', count(*), avg(n), max(n)
  from (select DOCUMENT_HKEY, count(distinct RISK_OBJECT_HKEY) as n from LNK_RISK_OBJECT_DOCUMENT group by 1);
--     top 10 risk_object keys by fan-out (to trace an implausible max)
select x1.parent_bk as risk_object_bk, count(distinct l.DOCUMENT_HKEY) as document_keys
  from LNK_RISK_OBJECT_DOCUMENT l join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as risk_object_hub_system, x2.record_source as document_hub_system, count(*) as rows_
  from LNK_RISK_OBJECT_DOCUMENT l
  left join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_risk_object_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_document_hub
  from LNK_RISK_OBJECT_DOCUMENT l
  join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_RISK_OBJECT -> LNK_RISK_OBJECT_DOCUMENT -> HUB_DOCUMENT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_RISK_OBJECT_DOCUMENT l join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY)
select 'stg2_mt_lnk__uwr_qpd_rskl__risk_object_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_RSKL__RISK_OBJECT_DOCUMENT s
  join HUB_RISK_OBJECT x1 on x1.RISK_OBJECT_HKEY = s.RISK_OBJECT_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_RISK_OBJECT_DOCUMENT;
-- >>> now run:  dbt run --select lnk_risk_object_document
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_RISK_OBJECT_DOCUMENT where dbt_run_ts = (select max(dbt_run_ts) from LNK_RISK_OBJECT_DOCUMENT);
--    duplicates after rerun: 0 rows expected
select RISK_OBJECT_DOCUMENT_HKEY, count(*) from LNK_RISK_OBJECT_DOCUMENT group by 1 having count(*) > 1;
-- ====================================================================================================
-- 06. lnk_claim_location    key: CLAIM_LOCATION_HKEY    legs: CLAIM_HKEY -> HUB_CLAIM, LOCATION_HKEY -> HUB_LOCATION    sources: 1
-- ====================================================================================================
select * from LNK_CLAIM_LOCATION limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_LOCATION_HKEY) as keys_ from LNK_CLAIM_LOCATION group by 1;
-- 2. duplicate link key: 0 rows expected
select CLAIM_LOCATION_HKEY, count(*) from LNK_CLAIM_LOCATION group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_CLAIM_LOCATION where CLAIM_LOCATION_HKEY is null or CLAIM_HKEY is null or LOCATION_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select CLAIM_LOCATION_HKEY, count(distinct CLAIM_HKEY, LOCATION_HKEY) as combos from LNK_CLAIM_LOCATION group by 1 having count(distinct CLAIM_HKEY, LOCATION_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select CLAIM_HKEY, LOCATION_HKEY, count(distinct CLAIM_LOCATION_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_CLAIM_LOCATION group by 1, 2 having count(distinct CLAIM_LOCATION_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.CLAIM_HKEY is null then l.CLAIM_HKEY end) as claim_hkey_not_in_hub_claim,
       count(distinct case when h2.LOCATION_HKEY is null then l.LOCATION_HKEY end) as location_hkey_not_in_hub_location
  from LNK_CLAIM_LOCATION l
  left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_LOCATION h2 on h2.LOCATION_HKEY = l.LOCATION_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.CLAIM_LOCATION_HKEY, iff(h1.CLAIM_HKEY is null, 'CLAIM_HKEY not in HUB_CLAIM', 'LOCATION_HKEY not in HUB_LOCATION') as why, l.load_datetime
  from LNK_CLAIM_LOCATION l left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY left join HUB_LOCATION h2 on h2.LOCATION_HKEY = l.LOCATION_HKEY
 where h1.CLAIM_HKEY is null or h2.LOCATION_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mt_lnk__clm_clmd_clmcov_msd_prop_pv__claim_location' as stg2, count(distinct s.CLAIM_LOCATION_HKEY) as stg2_keys, count(distinct case when l.CLAIM_LOCATION_HKEY is null then s.CLAIM_LOCATION_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMCOV_MSD_PROP_PV__CLAIM_LOCATION s left join LNK_CLAIM_LOCATION l on l.CLAIM_LOCATION_HKEY = s.CLAIM_LOCATION_HKEY where s.CLAIM_LOCATION_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mt_lnk__clm_clmd_clmcov_msd_prop_pv__claim_location' as stg2, count(*) as rows_, count_if(CLAIM_LOCATION_HKEY is null) as null_link_key, count_if(CLAIM_HKEY is null) as null_claim_hkey, count_if(LOCATION_HKEY is null) as null_location_hkey
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMCOV_MSD_PROP_PV__CLAIM_LOCATION;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_CLAIM_LOCATION;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_CLAIM_LOCATION;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(CLAIM_LOCATION_HKEY) <> 16) as bad_claim_location_hkey, count_if(length(CLAIM_HKEY) <> 16) as bad_claim_hkey,
       count_if(length(LOCATION_HKEY) <> 16) as bad_location_hkey from LNK_CLAIM_LOCATION;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mt_lnk__clm_clmd_clmcov_msd_prop_pv__claim_location' as stg2, count(*) as keyed_rows,
       count_if(CLAIM_LOCATION_HKEY <> md5_binary(nullif(upper(trim(cast(CLAIM_LOCATION_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMCOV_MSD_PROP_PV__CLAIM_LOCATION where CLAIM_LOCATION_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_CLAIM) as h1_last, (select max(dbt_run_ts) from HUB_LOCATION) as h2_last)
select count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts >  hr.h1_last) as claim_hkey_timing_gap,
       count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts <= hr.h1_last) as claim_hkey_real_missing,
       count_if(x2.LOCATION_HKEY is null and l.dbt_run_ts >  hr.h2_last) as location_hkey_timing_gap,
       count_if(x2.LOCATION_HKEY is null and l.dbt_run_ts <= hr.h2_last) as location_hkey_real_missing
  from LNK_CLAIM_LOCATION l cross join hr
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_CLAIM -> LNK_CLAIM_LOCATION -> HUB_LOCATION) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as claim_bk, x2.parent_bk as location_bk, l.load_datetime
  from LNK_CLAIM_LOCATION l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_CLAIM' as hub, x.record_source, count(*) as hub_keys, count(k.CLAIM_HKEY) as keys_in_link,
       round(100 * count(k.CLAIM_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_CLAIM x left join (select distinct CLAIM_HKEY from LNK_CLAIM_LOCATION) k on k.CLAIM_HKEY = x.CLAIM_HKEY group by 1, 2
union all
select 'HUB_LOCATION', x.record_source, count(*), count(k.LOCATION_HKEY), round(100 * count(k.LOCATION_HKEY) / nullif(count(*), 0), 2)
  from HUB_LOCATION x left join (select distinct LOCATION_HKEY from LNK_CLAIM_LOCATION) k on k.LOCATION_HKEY = x.LOCATION_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many location keys per claim key and the reverse (information; check max_fan_out is plausible)
select 'claim -> location' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select CLAIM_HKEY, count(distinct LOCATION_HKEY) as n from LNK_CLAIM_LOCATION group by 1)
union all
select 'location -> claim', count(*), avg(n), max(n)
  from (select LOCATION_HKEY, count(distinct CLAIM_HKEY) as n from LNK_CLAIM_LOCATION group by 1);
--     top 10 claim keys by fan-out (to trace an implausible max)
select x1.parent_bk as claim_bk, count(distinct l.LOCATION_HKEY) as location_keys
  from LNK_CLAIM_LOCATION l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as claim_hub_system, x2.record_source as location_hub_system, count(*) as rows_
  from LNK_CLAIM_LOCATION l
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_claim_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_location_hub
  from LNK_CLAIM_LOCATION l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_CLAIM -> LNK_CLAIM_LOCATION -> HUB_LOCATION;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_CLAIM_LOCATION l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY)
select 'stg2_mt_lnk__clm_clmd_clmcov_msd_prop_pv__claim_location' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__CLM_CLMD_CLMCOV_MSD_PROP_PV__CLAIM_LOCATION s
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = s.CLAIM_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = s.LOCATION_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_LOCATION_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CLAIM_LOCATION;
-- >>> now run:  dbt run --select lnk_claim_location
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_CLAIM_LOCATION where dbt_run_ts = (select max(dbt_run_ts) from LNK_CLAIM_LOCATION);
--    duplicates after rerun: 0 rows expected
select CLAIM_LOCATION_HKEY, count(*) from LNK_CLAIM_LOCATION group by 1 having count(*) > 1;
