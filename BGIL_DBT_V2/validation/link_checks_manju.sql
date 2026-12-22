-- Validation script (manju): 6 links. Run each block top to bottom in the Snowflake worksheet. Expected result is in each comment.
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
-- Checks 6, 9-11 and 13 follow the usual Data Vault 2.0 link test set (referential integrity, uniqueness, hash-key
-- recomputation, load order); see AutomateDV NULL handling / loading docs and the Validatar DV2 test catalog.
-- Hash recomputation (12) uses the project's AutomateDV defaults: MD5, UPPER(TRIM(...)), NULLIF '' -> NULL.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;
-- ====================================================================================================
-- 01. lnk_agreement_party    key: AGREEMENT_PARTY_HKEY    legs: AGREEMENT_HKEY -> HUB_AGREEMENT, PARTY_HKEY -> HUB_PARTY    sources: 3
-- ====================================================================================================
select * from LNK_AGREEMENT_PARTY limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct AGREEMENT_PARTY_HKEY) as keys_ from LNK_AGREEMENT_PARTY group by 1;
-- 2. duplicate link key: 0 rows expected
select AGREEMENT_PARTY_HKEY, count(*) from LNK_AGREEMENT_PARTY group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_AGREEMENT_PARTY where AGREEMENT_PARTY_HKEY is null or AGREEMENT_HKEY is null or PARTY_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select AGREEMENT_PARTY_HKEY, count(distinct AGREEMENT_HKEY, PARTY_HKEY) as combos from LNK_AGREEMENT_PARTY group by 1 having count(distinct AGREEMENT_HKEY, PARTY_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select AGREEMENT_HKEY, PARTY_HKEY, count(distinct AGREEMENT_PARTY_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_AGREEMENT_PARTY group by 1, 2 having count(distinct AGREEMENT_PARTY_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.AGREEMENT_HKEY is null then l.AGREEMENT_HKEY end) as agreement_hkey_not_in_hub_agreement,
       count(distinct case when h2.PARTY_HKEY is null then l.PARTY_HKEY end) as party_hkey_not_in_hub_party
  from LNK_AGREEMENT_PARTY l
  left join HUB_AGREEMENT h1 on h1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
  left join HUB_PARTY h2 on h2.PARTY_HKEY = l.PARTY_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.AGREEMENT_PARTY_HKEY, iff(h1.AGREEMENT_HKEY is null, 'AGREEMENT_HKEY not in HUB_AGREEMENT', 'PARTY_HKEY not in HUB_PARTY') as why, l.load_datetime
  from LNK_AGREEMENT_PARTY l left join HUB_AGREEMENT h1 on h1.AGREEMENT_HKEY = l.AGREEMENT_HKEY left join HUB_PARTY h2 on h2.PARTY_HKEY = l.PARTY_HKEY
 where h1.AGREEMENT_HKEY is null or h2.PARTY_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_op_lnk__bjaz_intermediary__agreement_party' as stg2, count(distinct s.AGREEMENT_PARTY_HKEY) as stg2_keys, count(distinct case when l.AGREEMENT_PARTY_HKEY is null then s.AGREEMENT_PARTY_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_INTERMEDIARY__AGREEMENT_PARTY s left join LNK_AGREEMENT_PARTY l on l.AGREEMENT_PARTY_HKEY = s.AGREEMENT_PARTY_HKEY where s.AGREEMENT_PARTY_HKEY is not null union all
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_party' as stg2, count(distinct s.AGREEMENT_PARTY_HKEY) as stg2_keys, count(distinct case when l.AGREEMENT_PARTY_HKEY is null then s.AGREEMENT_PARTY_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__AGREEMENT_PARTY s left join LNK_AGREEMENT_PARTY l on l.AGREEMENT_PARTY_HKEY = s.AGREEMENT_PARTY_HKEY where s.AGREEMENT_PARTY_HKEY is not null union all
select 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_party' as stg2, count(distinct s.AGREEMENT_PARTY_HKEY) as stg2_keys, count(distinct case when l.AGREEMENT_PARTY_HKEY is null then s.AGREEMENT_PARTY_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OT_LNK__BJAZ_TRV_LOADER_LOG_TABLE__AGREEMENT_PARTY s left join LNK_AGREEMENT_PARTY l on l.AGREEMENT_PARTY_HKEY = s.AGREEMENT_PARTY_HKEY where s.AGREEMENT_PARTY_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_op_lnk__bjaz_intermediary__agreement_party' as stg2, count(*) as rows_, count_if(AGREEMENT_PARTY_HKEY is null) as null_link_key, count_if(AGREEMENT_HKEY is null) as null_agreement_hkey, count_if(PARTY_HKEY is null) as null_party_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_INTERMEDIARY__AGREEMENT_PARTY union all
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_party' as stg2, count(*) as rows_, count_if(AGREEMENT_PARTY_HKEY is null) as null_link_key, count_if(AGREEMENT_HKEY is null) as null_agreement_hkey, count_if(PARTY_HKEY is null) as null_party_hkey
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__AGREEMENT_PARTY union all
select 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_party' as stg2, count(*) as rows_, count_if(AGREEMENT_PARTY_HKEY is null) as null_link_key, count_if(AGREEMENT_HKEY is null) as null_agreement_hkey, count_if(PARTY_HKEY is null) as null_party_hkey
  from INTERMEDIATE.STG2_OT_LNK__BJAZ_TRV_LOADER_LOG_TABLE__AGREEMENT_PARTY;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_AGREEMENT_PARTY;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_AGREEMENT_PARTY;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(AGREEMENT_PARTY_HKEY) <> 16) as bad_agreement_party_hkey, count_if(length(AGREEMENT_HKEY) <> 16) as bad_agreement_hkey,
       count_if(length(PARTY_HKEY) <> 16) as bad_party_hkey from LNK_AGREEMENT_PARTY;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_op_lnk__bjaz_intermediary__agreement_party' as stg2, count(*) as keyed_rows,
       count_if(AGREEMENT_PARTY_HKEY <> md5_binary(nullif(upper(trim(cast(AGREEMENT_PARTY_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_INTERMEDIARY__AGREEMENT_PARTY where AGREEMENT_PARTY_HKEY is not null union all
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_party' as stg2, count(*) as keyed_rows,
       count_if(AGREEMENT_PARTY_HKEY <> md5_binary(nullif(upper(trim(cast(AGREEMENT_PARTY_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__AGREEMENT_PARTY where AGREEMENT_PARTY_HKEY is not null union all
select 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_party' as stg2, count(*) as keyed_rows,
       count_if(AGREEMENT_PARTY_HKEY <> md5_binary(nullif(upper(trim(cast(AGREEMENT_PARTY_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OT_LNK__BJAZ_TRV_LOADER_LOG_TABLE__AGREEMENT_PARTY where AGREEMENT_PARTY_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_AGREEMENT) as h1_last, (select max(dbt_run_ts) from HUB_PARTY) as h2_last)
select count_if(x1.AGREEMENT_HKEY is null and l.dbt_run_ts >  hr.h1_last) as agreement_hkey_timing_gap,
       count_if(x1.AGREEMENT_HKEY is null and l.dbt_run_ts <= hr.h1_last) as agreement_hkey_real_missing,
       count_if(x2.PARTY_HKEY is null and l.dbt_run_ts >  hr.h2_last) as party_hkey_timing_gap,
       count_if(x2.PARTY_HKEY is null and l.dbt_run_ts <= hr.h2_last) as party_hkey_real_missing
  from LNK_AGREEMENT_PARTY l cross join hr
  left join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
  left join HUB_PARTY x2 on x2.PARTY_HKEY = l.PARTY_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_AGREEMENT -> LNK_AGREEMENT_PARTY -> HUB_PARTY) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as agreement_bk, x2.parent_bk as party_bk, l.load_datetime
  from LNK_AGREEMENT_PARTY l
  join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
  join HUB_PARTY x2 on x2.PARTY_HKEY = l.PARTY_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_AGREEMENT' as hub, x.record_source, count(*) as hub_keys, count(k.AGREEMENT_HKEY) as keys_in_link,
       round(100 * count(k.AGREEMENT_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_AGREEMENT x left join (select distinct AGREEMENT_HKEY from LNK_AGREEMENT_PARTY) k on k.AGREEMENT_HKEY = x.AGREEMENT_HKEY group by 1, 2
union all
select 'HUB_PARTY', x.record_source, count(*), count(k.PARTY_HKEY), round(100 * count(k.PARTY_HKEY) / nullif(count(*), 0), 2)
  from HUB_PARTY x left join (select distinct PARTY_HKEY from LNK_AGREEMENT_PARTY) k on k.PARTY_HKEY = x.PARTY_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many party keys per agreement key and the reverse (information; check max_fan_out is plausible)
select 'agreement -> party' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select AGREEMENT_HKEY, count(distinct PARTY_HKEY) as n from LNK_AGREEMENT_PARTY group by 1)
union all
select 'party -> agreement', count(*), avg(n), max(n)
  from (select PARTY_HKEY, count(distinct AGREEMENT_HKEY) as n from LNK_AGREEMENT_PARTY group by 1);
--     top 10 agreement keys by fan-out (to trace an implausible max)
select x1.parent_bk as agreement_bk, count(distinct l.PARTY_HKEY) as party_keys
  from LNK_AGREEMENT_PARTY l join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as agreement_hub_system, x2.record_source as party_hub_system, count(*) as rows_
  from LNK_AGREEMENT_PARTY l
  left join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
  left join HUB_PARTY x2 on x2.PARTY_HKEY = l.PARTY_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_agreement_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_party_hub
  from LNK_AGREEMENT_PARTY l
  join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY
  join HUB_PARTY x2 on x2.PARTY_HKEY = l.PARTY_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_AGREEMENT -> LNK_AGREEMENT_PARTY -> HUB_PARTY;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_AGREEMENT_PARTY l join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = l.AGREEMENT_HKEY join HUB_PARTY x2 on x2.PARTY_HKEY = l.PARTY_HKEY)
select 'stg2_op_lnk__bjaz_intermediary__agreement_party' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_INTERMEDIARY__AGREEMENT_PARTY s
  join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = s.AGREEMENT_HKEY
  join HUB_PARTY x2 on x2.PARTY_HKEY = s.PARTY_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_ot_lnk__ba_trv_data_policy_dtls__agreement_party' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OT_LNK__BA_TRV_DATA_POLICY_DTLS__AGREEMENT_PARTY s
  join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = s.AGREEMENT_HKEY
  join HUB_PARTY x2 on x2.PARTY_HKEY = s.PARTY_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_ot_lnk__bjaz_trv_loader_log_table__agreement_party' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OT_LNK__BJAZ_TRV_LOADER_LOG_TABLE__AGREEMENT_PARTY s
  join HUB_AGREEMENT x1 on x1.AGREEMENT_HKEY = s.AGREEMENT_HKEY
  join HUB_PARTY x2 on x2.PARTY_HKEY = s.PARTY_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct AGREEMENT_PARTY_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_AGREEMENT_PARTY;
-- >>> now run:  dbt run --select lnk_agreement_party
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_AGREEMENT_PARTY where dbt_run_ts = (select max(dbt_run_ts) from LNK_AGREEMENT_PARTY);
--    duplicates after rerun: 0 rows expected
select AGREEMENT_PARTY_HKEY, count(*) from LNK_AGREEMENT_PARTY group by 1 having count(*) > 1;
-- ====================================================================================================
-- 02. lnk_channel_org_unit    key: CHANNEL_ORG_UNIT_HKEY    legs: DISTRIBUTION_CHANNEL_HKEY -> HUB_DISTRIBUTION_CHANNEL, ORG_UNIT_HKEY -> HUB_ORG_UNIT    sources: 3
-- ====================================================================================================
select * from LNK_CHANNEL_ORG_UNIT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CHANNEL_ORG_UNIT_HKEY) as keys_ from LNK_CHANNEL_ORG_UNIT group by 1;
-- 2. duplicate link key: 0 rows expected
select CHANNEL_ORG_UNIT_HKEY, count(*) from LNK_CHANNEL_ORG_UNIT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_CHANNEL_ORG_UNIT where CHANNEL_ORG_UNIT_HKEY is null or DISTRIBUTION_CHANNEL_HKEY is null or ORG_UNIT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select CHANNEL_ORG_UNIT_HKEY, count(distinct DISTRIBUTION_CHANNEL_HKEY, ORG_UNIT_HKEY) as combos from LNK_CHANNEL_ORG_UNIT group by 1 having count(distinct DISTRIBUTION_CHANNEL_HKEY, ORG_UNIT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select DISTRIBUTION_CHANNEL_HKEY, ORG_UNIT_HKEY, count(distinct CHANNEL_ORG_UNIT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_CHANNEL_ORG_UNIT group by 1, 2 having count(distinct CHANNEL_ORG_UNIT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.DISTRIBUTION_CHANNEL_HKEY is null then l.DISTRIBUTION_CHANNEL_HKEY end) as distribution_channel_hkey_not_in_hub_distribution_channel,
       count(distinct case when h2.ORG_UNIT_HKEY is null then l.ORG_UNIT_HKEY end) as org_unit_hkey_not_in_hub_org_unit
  from LNK_CHANNEL_ORG_UNIT l
  left join HUB_DISTRIBUTION_CHANNEL h1 on h1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
  left join HUB_ORG_UNIT h2 on h2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.CHANNEL_ORG_UNIT_HKEY, iff(h1.DISTRIBUTION_CHANNEL_HKEY is null, 'DISTRIBUTION_CHANNEL_HKEY not in HUB_DISTRIBUTION_CHANNEL', 'ORG_UNIT_HKEY not in HUB_ORG_UNIT') as why, l.load_datetime
  from LNK_CHANNEL_ORG_UNIT l left join HUB_DISTRIBUTION_CHANNEL h1 on h1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY left join HUB_ORG_UNIT h2 on h2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
 where h1.DISTRIBUTION_CHANNEL_HKEY is null or h2.ORG_UNIT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mp_lnk__pd_prop_sp_pv__channel_org_unit' as stg2, count(distinct s.CHANNEL_ORG_UNIT_HKEY) as stg2_keys, count(distinct case when l.CHANNEL_ORG_UNIT_HKEY is null then s.CHANNEL_ORG_UNIT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__CHANNEL_ORG_UNIT s left join LNK_CHANNEL_ORG_UNIT l on l.CHANNEL_ORG_UNIT_HKEY = s.CHANNEL_ORG_UNIT_HKEY where s.CHANNEL_ORG_UNIT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_polp_sp_pv__channel_org_unit' as stg2, count(distinct s.CHANNEL_ORG_UNIT_HKEY) as stg2_keys, count(distinct case when l.CHANNEL_ORG_UNIT_HKEY is null then s.CHANNEL_ORG_UNIT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_POLP_SP_PV__CHANNEL_ORG_UNIT s left join LNK_CHANNEL_ORG_UNIT l on l.CHANNEL_ORG_UNIT_HKEY = s.CHANNEL_ORG_UNIT_HKEY where s.CHANNEL_ORG_UNIT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_qpd_polp_rl_pv__channel_org_unit' as stg2, count(distinct s.CHANNEL_ORG_UNIT_HKEY) as stg2_keys, count(distinct case when l.CHANNEL_ORG_UNIT_HKEY is null then s.CHANNEL_ORG_UNIT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_POLP_RL_PV__CHANNEL_ORG_UNIT s left join LNK_CHANNEL_ORG_UNIT l on l.CHANNEL_ORG_UNIT_HKEY = s.CHANNEL_ORG_UNIT_HKEY where s.CHANNEL_ORG_UNIT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mp_lnk__pd_prop_sp_pv__channel_org_unit' as stg2, count(*) as rows_, count_if(CHANNEL_ORG_UNIT_HKEY is null) as null_link_key, count_if(DISTRIBUTION_CHANNEL_HKEY is null) as null_distribution_channel_hkey, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__CHANNEL_ORG_UNIT union all
select 'stg2_mt_lnk__uwr_pol_polp_sp_pv__channel_org_unit' as stg2, count(*) as rows_, count_if(CHANNEL_ORG_UNIT_HKEY is null) as null_link_key, count_if(DISTRIBUTION_CHANNEL_HKEY is null) as null_distribution_channel_hkey, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_POLP_SP_PV__CHANNEL_ORG_UNIT union all
select 'stg2_mt_lnk__uwr_qpd_polp_rl_pv__channel_org_unit' as stg2, count(*) as rows_, count_if(CHANNEL_ORG_UNIT_HKEY is null) as null_link_key, count_if(DISTRIBUTION_CHANNEL_HKEY is null) as null_distribution_channel_hkey, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_POLP_RL_PV__CHANNEL_ORG_UNIT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_CHANNEL_ORG_UNIT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_CHANNEL_ORG_UNIT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(CHANNEL_ORG_UNIT_HKEY) <> 16) as bad_channel_org_unit_hkey, count_if(length(DISTRIBUTION_CHANNEL_HKEY) <> 16) as bad_distribution_channel_hkey,
       count_if(length(ORG_UNIT_HKEY) <> 16) as bad_org_unit_hkey from LNK_CHANNEL_ORG_UNIT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mp_lnk__pd_prop_sp_pv__channel_org_unit' as stg2, count(*) as keyed_rows,
       count_if(CHANNEL_ORG_UNIT_HKEY <> md5_binary(nullif(upper(trim(cast(CHANNEL_ORG_UNIT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__CHANNEL_ORG_UNIT where CHANNEL_ORG_UNIT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_polp_sp_pv__channel_org_unit' as stg2, count(*) as keyed_rows,
       count_if(CHANNEL_ORG_UNIT_HKEY <> md5_binary(nullif(upper(trim(cast(CHANNEL_ORG_UNIT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_POLP_SP_PV__CHANNEL_ORG_UNIT where CHANNEL_ORG_UNIT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_qpd_polp_rl_pv__channel_org_unit' as stg2, count(*) as keyed_rows,
       count_if(CHANNEL_ORG_UNIT_HKEY <> md5_binary(nullif(upper(trim(cast(CHANNEL_ORG_UNIT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_POLP_RL_PV__CHANNEL_ORG_UNIT where CHANNEL_ORG_UNIT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_DISTRIBUTION_CHANNEL) as h1_last, (select max(dbt_run_ts) from HUB_ORG_UNIT) as h2_last)
select count_if(x1.DISTRIBUTION_CHANNEL_HKEY is null and l.dbt_run_ts >  hr.h1_last) as distribution_channel_hkey_timing_gap,
       count_if(x1.DISTRIBUTION_CHANNEL_HKEY is null and l.dbt_run_ts <= hr.h1_last) as distribution_channel_hkey_real_missing,
       count_if(x2.ORG_UNIT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as org_unit_hkey_timing_gap,
       count_if(x2.ORG_UNIT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as org_unit_hkey_real_missing
  from LNK_CHANNEL_ORG_UNIT l cross join hr
  left join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
  left join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_DISTRIBUTION_CHANNEL -> LNK_CHANNEL_ORG_UNIT -> HUB_ORG_UNIT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as distribution_channel_bk, x2.parent_bk as org_unit_bk, l.load_datetime
  from LNK_CHANNEL_ORG_UNIT l
  join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
  join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_DISTRIBUTION_CHANNEL' as hub, x.record_source, count(*) as hub_keys, count(k.DISTRIBUTION_CHANNEL_HKEY) as keys_in_link,
       round(100 * count(k.DISTRIBUTION_CHANNEL_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_DISTRIBUTION_CHANNEL x left join (select distinct DISTRIBUTION_CHANNEL_HKEY from LNK_CHANNEL_ORG_UNIT) k on k.DISTRIBUTION_CHANNEL_HKEY = x.DISTRIBUTION_CHANNEL_HKEY group by 1, 2
union all
select 'HUB_ORG_UNIT', x.record_source, count(*), count(k.ORG_UNIT_HKEY), round(100 * count(k.ORG_UNIT_HKEY) / nullif(count(*), 0), 2)
  from HUB_ORG_UNIT x left join (select distinct ORG_UNIT_HKEY from LNK_CHANNEL_ORG_UNIT) k on k.ORG_UNIT_HKEY = x.ORG_UNIT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many org_unit keys per distribution_channel key and the reverse (information; check max_fan_out is plausible)
select 'distribution_channel -> org_unit' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select DISTRIBUTION_CHANNEL_HKEY, count(distinct ORG_UNIT_HKEY) as n from LNK_CHANNEL_ORG_UNIT group by 1)
union all
select 'org_unit -> distribution_channel', count(*), avg(n), max(n)
  from (select ORG_UNIT_HKEY, count(distinct DISTRIBUTION_CHANNEL_HKEY) as n from LNK_CHANNEL_ORG_UNIT group by 1);
--     top 10 distribution_channel keys by fan-out (to trace an implausible max)
select x1.parent_bk as distribution_channel_bk, count(distinct l.ORG_UNIT_HKEY) as org_unit_keys
  from LNK_CHANNEL_ORG_UNIT l join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as distribution_channel_hub_system, x2.record_source as org_unit_hub_system, count(*) as rows_
  from LNK_CHANNEL_ORG_UNIT l
  left join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
  left join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_distribution_channel_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_org_unit_hub
  from LNK_CHANNEL_ORG_UNIT l
  join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY
  join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_DISTRIBUTION_CHANNEL -> LNK_CHANNEL_ORG_UNIT -> HUB_ORG_UNIT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_CHANNEL_ORG_UNIT l join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = l.DISTRIBUTION_CHANNEL_HKEY join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY)
select 'stg2_mp_lnk__pd_prop_sp_pv__channel_org_unit' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__CHANNEL_ORG_UNIT s
  join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = s.DISTRIBUTION_CHANNEL_HKEY
  join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_mt_lnk__uwr_pol_polp_sp_pv__channel_org_unit' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_POLP_SP_PV__CHANNEL_ORG_UNIT s
  join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = s.DISTRIBUTION_CHANNEL_HKEY
  join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_mt_lnk__uwr_qpd_polp_rl_pv__channel_org_unit' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD_POLP_RL_PV__CHANNEL_ORG_UNIT s
  join HUB_DISTRIBUTION_CHANNEL x1 on x1.DISTRIBUTION_CHANNEL_HKEY = s.DISTRIBUTION_CHANNEL_HKEY
  join HUB_ORG_UNIT x2 on x2.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CHANNEL_ORG_UNIT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CHANNEL_ORG_UNIT;
-- >>> now run:  dbt run --select lnk_channel_org_unit
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_CHANNEL_ORG_UNIT where dbt_run_ts = (select max(dbt_run_ts) from LNK_CHANNEL_ORG_UNIT);
--    duplicates after rerun: 0 rows expected
select CHANNEL_ORG_UNIT_HKEY, count(*) from LNK_CHANNEL_ORG_UNIT group by 1 having count(*) > 1;
-- ====================================================================================================
-- 03. lnk_claim_risk_object    key: CLAIM_RISK_OBJECT_HKEY    legs: CLAIM_HKEY -> HUB_CLAIM, RISK_OBJECT_HKEY -> HUB_RISK_OBJECT    sources: 1
-- ====================================================================================================
select * from LNK_CLAIM_RISK_OBJECT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct CLAIM_RISK_OBJECT_HKEY) as keys_ from LNK_CLAIM_RISK_OBJECT group by 1;
-- 2. duplicate link key: 0 rows expected
select CLAIM_RISK_OBJECT_HKEY, count(*) from LNK_CLAIM_RISK_OBJECT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_CLAIM_RISK_OBJECT where CLAIM_RISK_OBJECT_HKEY is null or CLAIM_HKEY is null or RISK_OBJECT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select CLAIM_RISK_OBJECT_HKEY, count(distinct CLAIM_HKEY, RISK_OBJECT_HKEY) as combos from LNK_CLAIM_RISK_OBJECT group by 1 having count(distinct CLAIM_HKEY, RISK_OBJECT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select CLAIM_HKEY, RISK_OBJECT_HKEY, count(distinct CLAIM_RISK_OBJECT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_CLAIM_RISK_OBJECT group by 1, 2 having count(distinct CLAIM_RISK_OBJECT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.CLAIM_HKEY is null then l.CLAIM_HKEY end) as claim_hkey_not_in_hub_claim,
       count(distinct case when h2.RISK_OBJECT_HKEY is null then l.RISK_OBJECT_HKEY end) as risk_object_hkey_not_in_hub_risk_object
  from LNK_CLAIM_RISK_OBJECT l
  left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_RISK_OBJECT h2 on h2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.CLAIM_RISK_OBJECT_HKEY, iff(h1.CLAIM_HKEY is null, 'CLAIM_HKEY not in HUB_CLAIM', 'RISK_OBJECT_HKEY not in HUB_RISK_OBJECT') as why, l.load_datetime
  from LNK_CLAIM_RISK_OBJECT l left join HUB_CLAIM h1 on h1.CLAIM_HKEY = l.CLAIM_HKEY left join HUB_RISK_OBJECT h2 on h2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
 where h1.CLAIM_HKEY is null or h2.RISK_OBJECT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_op_lnk__clm_interested_parties__claim_risk_object' as stg2, count(distinct s.CLAIM_RISK_OBJECT_HKEY) as stg2_keys, count(distinct case when l.CLAIM_RISK_OBJECT_HKEY is null then s.CLAIM_RISK_OBJECT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__CLM_INTERESTED_PARTIES__CLAIM_RISK_OBJECT s left join LNK_CLAIM_RISK_OBJECT l on l.CLAIM_RISK_OBJECT_HKEY = s.CLAIM_RISK_OBJECT_HKEY where s.CLAIM_RISK_OBJECT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_op_lnk__clm_interested_parties__claim_risk_object' as stg2, count(*) as rows_, count_if(CLAIM_RISK_OBJECT_HKEY is null) as null_link_key, count_if(CLAIM_HKEY is null) as null_claim_hkey, count_if(RISK_OBJECT_HKEY is null) as null_risk_object_hkey
  from INTERMEDIATE.STG2_OP_LNK__CLM_INTERESTED_PARTIES__CLAIM_RISK_OBJECT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_CLAIM_RISK_OBJECT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_CLAIM_RISK_OBJECT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(CLAIM_RISK_OBJECT_HKEY) <> 16) as bad_claim_risk_object_hkey, count_if(length(CLAIM_HKEY) <> 16) as bad_claim_hkey,
       count_if(length(RISK_OBJECT_HKEY) <> 16) as bad_risk_object_hkey from LNK_CLAIM_RISK_OBJECT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_op_lnk__clm_interested_parties__claim_risk_object' as stg2, count(*) as keyed_rows,
       count_if(CLAIM_RISK_OBJECT_HKEY <> md5_binary(nullif(upper(trim(cast(CLAIM_RISK_OBJECT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__CLM_INTERESTED_PARTIES__CLAIM_RISK_OBJECT where CLAIM_RISK_OBJECT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_CLAIM) as h1_last, (select max(dbt_run_ts) from HUB_RISK_OBJECT) as h2_last)
select count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts >  hr.h1_last) as claim_hkey_timing_gap,
       count_if(x1.CLAIM_HKEY is null and l.dbt_run_ts <= hr.h1_last) as claim_hkey_real_missing,
       count_if(x2.RISK_OBJECT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as risk_object_hkey_timing_gap,
       count_if(x2.RISK_OBJECT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as risk_object_hkey_real_missing
  from LNK_CLAIM_RISK_OBJECT l cross join hr
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_CLAIM -> LNK_CLAIM_RISK_OBJECT -> HUB_RISK_OBJECT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as claim_bk, x2.parent_bk as risk_object_bk, l.load_datetime
  from LNK_CLAIM_RISK_OBJECT l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_CLAIM' as hub, x.record_source, count(*) as hub_keys, count(k.CLAIM_HKEY) as keys_in_link,
       round(100 * count(k.CLAIM_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_CLAIM x left join (select distinct CLAIM_HKEY from LNK_CLAIM_RISK_OBJECT) k on k.CLAIM_HKEY = x.CLAIM_HKEY group by 1, 2
union all
select 'HUB_RISK_OBJECT', x.record_source, count(*), count(k.RISK_OBJECT_HKEY), round(100 * count(k.RISK_OBJECT_HKEY) / nullif(count(*), 0), 2)
  from HUB_RISK_OBJECT x left join (select distinct RISK_OBJECT_HKEY from LNK_CLAIM_RISK_OBJECT) k on k.RISK_OBJECT_HKEY = x.RISK_OBJECT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many risk_object keys per claim key and the reverse (information; check max_fan_out is plausible)
select 'claim -> risk_object' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select CLAIM_HKEY, count(distinct RISK_OBJECT_HKEY) as n from LNK_CLAIM_RISK_OBJECT group by 1)
union all
select 'risk_object -> claim', count(*), avg(n), max(n)
  from (select RISK_OBJECT_HKEY, count(distinct CLAIM_HKEY) as n from LNK_CLAIM_RISK_OBJECT group by 1);
--     top 10 claim keys by fan-out (to trace an implausible max)
select x1.parent_bk as claim_bk, count(distinct l.RISK_OBJECT_HKEY) as risk_object_keys
  from LNK_CLAIM_RISK_OBJECT l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as claim_hub_system, x2.record_source as risk_object_hub_system, count(*) as rows_
  from LNK_CLAIM_RISK_OBJECT l
  left join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  left join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_claim_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_risk_object_hub
  from LNK_CLAIM_RISK_OBJECT l
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY
  join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_CLAIM -> LNK_CLAIM_RISK_OBJECT -> HUB_RISK_OBJECT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_CLAIM_RISK_OBJECT l join HUB_CLAIM x1 on x1.CLAIM_HKEY = l.CLAIM_HKEY join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = l.RISK_OBJECT_HKEY)
select 'stg2_op_lnk__clm_interested_parties__claim_risk_object' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__CLM_INTERESTED_PARTIES__CLAIM_RISK_OBJECT s
  join HUB_CLAIM x1 on x1.CLAIM_HKEY = s.CLAIM_HKEY
  join HUB_RISK_OBJECT x2 on x2.RISK_OBJECT_HKEY = s.RISK_OBJECT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_RISK_OBJECT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CLAIM_RISK_OBJECT;
-- >>> now run:  dbt run --select lnk_claim_risk_object
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_CLAIM_RISK_OBJECT where dbt_run_ts = (select max(dbt_run_ts) from LNK_CLAIM_RISK_OBJECT);
--    duplicates after rerun: 0 rows expected
select CLAIM_RISK_OBJECT_HKEY, count(*) from LNK_CLAIM_RISK_OBJECT group by 1 having count(*) > 1;
-- ====================================================================================================
-- 04. lnk_org_unit_location    key: ORG_UNIT_LOCATION_HKEY    legs: ORG_UNIT_HKEY -> HUB_ORG_UNIT, LOCATION_HKEY -> HUB_LOCATION    sources: 3
-- ====================================================================================================
select * from LNK_ORG_UNIT_LOCATION limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct ORG_UNIT_LOCATION_HKEY) as keys_ from LNK_ORG_UNIT_LOCATION group by 1;
-- 2. duplicate link key: 0 rows expected
select ORG_UNIT_LOCATION_HKEY, count(*) from LNK_ORG_UNIT_LOCATION group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_ORG_UNIT_LOCATION where ORG_UNIT_LOCATION_HKEY is null or ORG_UNIT_HKEY is null or LOCATION_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select ORG_UNIT_LOCATION_HKEY, count(distinct ORG_UNIT_HKEY, LOCATION_HKEY) as combos from LNK_ORG_UNIT_LOCATION group by 1 having count(distinct ORG_UNIT_HKEY, LOCATION_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select ORG_UNIT_HKEY, LOCATION_HKEY, count(distinct ORG_UNIT_LOCATION_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_ORG_UNIT_LOCATION group by 1, 2 having count(distinct ORG_UNIT_LOCATION_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.ORG_UNIT_HKEY is null then l.ORG_UNIT_HKEY end) as org_unit_hkey_not_in_hub_org_unit,
       count(distinct case when h2.LOCATION_HKEY is null then l.LOCATION_HKEY end) as location_hkey_not_in_hub_location
  from LNK_ORG_UNIT_LOCATION l
  left join HUB_ORG_UNIT h1 on h1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
  left join HUB_LOCATION h2 on h2.LOCATION_HKEY = l.LOCATION_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.ORG_UNIT_LOCATION_HKEY, iff(h1.ORG_UNIT_HKEY is null, 'ORG_UNIT_HKEY not in HUB_ORG_UNIT', 'LOCATION_HKEY not in HUB_LOCATION') as why, l.load_datetime
  from LNK_ORG_UNIT_LOCATION l left join HUB_ORG_UNIT h1 on h1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY left join HUB_LOCATION h2 on h2.LOCATION_HKEY = l.LOCATION_HKEY
 where h1.ORG_UNIT_HKEY is null or h2.LOCATION_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_mp_lnk__pd_prop_sp_pv__org_unit_location' as stg2, count(distinct s.ORG_UNIT_LOCATION_HKEY) as stg2_keys, count(distinct case when l.ORG_UNIT_LOCATION_HKEY is null then s.ORG_UNIT_LOCATION_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__ORG_UNIT_LOCATION s left join LNK_ORG_UNIT_LOCATION l on l.ORG_UNIT_LOCATION_HKEY = s.ORG_UNIT_LOCATION_HKEY where s.ORG_UNIT_LOCATION_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_off_oa__org_unit_location' as stg2, count(distinct s.ORG_UNIT_LOCATION_HKEY) as stg2_keys, count(distinct case when l.ORG_UNIT_LOCATION_HKEY is null then s.ORG_UNIT_LOCATION_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA__ORG_UNIT_LOCATION s left join LNK_ORG_UNIT_LOCATION l on l.ORG_UNIT_LOCATION_HKEY = s.ORG_UNIT_LOCATION_HKEY where s.ORG_UNIT_LOCATION_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_off_oa_address_prop_pv__org_unit_location' as stg2, count(distinct s.ORG_UNIT_LOCATION_HKEY) as stg2_keys, count(distinct case when l.ORG_UNIT_LOCATION_HKEY is null then s.ORG_UNIT_LOCATION_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA_ADDRESS_PROP_PV__ORG_UNIT_LOCATION s left join LNK_ORG_UNIT_LOCATION l on l.ORG_UNIT_LOCATION_HKEY = s.ORG_UNIT_LOCATION_HKEY where s.ORG_UNIT_LOCATION_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_mp_lnk__pd_prop_sp_pv__org_unit_location' as stg2, count(*) as rows_, count_if(ORG_UNIT_LOCATION_HKEY is null) as null_link_key, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey, count_if(LOCATION_HKEY is null) as null_location_hkey
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__ORG_UNIT_LOCATION union all
select 'stg2_mt_lnk__uwr_pol_off_oa__org_unit_location' as stg2, count(*) as rows_, count_if(ORG_UNIT_LOCATION_HKEY is null) as null_link_key, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey, count_if(LOCATION_HKEY is null) as null_location_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA__ORG_UNIT_LOCATION union all
select 'stg2_mt_lnk__uwr_pol_off_oa_address_prop_pv__org_unit_location' as stg2, count(*) as rows_, count_if(ORG_UNIT_LOCATION_HKEY is null) as null_link_key, count_if(ORG_UNIT_HKEY is null) as null_org_unit_hkey, count_if(LOCATION_HKEY is null) as null_location_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA_ADDRESS_PROP_PV__ORG_UNIT_LOCATION;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_ORG_UNIT_LOCATION;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_ORG_UNIT_LOCATION;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(ORG_UNIT_LOCATION_HKEY) <> 16) as bad_org_unit_location_hkey, count_if(length(ORG_UNIT_HKEY) <> 16) as bad_org_unit_hkey,
       count_if(length(LOCATION_HKEY) <> 16) as bad_location_hkey from LNK_ORG_UNIT_LOCATION;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_mp_lnk__pd_prop_sp_pv__org_unit_location' as stg2, count(*) as keyed_rows,
       count_if(ORG_UNIT_LOCATION_HKEY <> md5_binary(nullif(upper(trim(cast(ORG_UNIT_LOCATION_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__ORG_UNIT_LOCATION where ORG_UNIT_LOCATION_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_off_oa__org_unit_location' as stg2, count(*) as keyed_rows,
       count_if(ORG_UNIT_LOCATION_HKEY <> md5_binary(nullif(upper(trim(cast(ORG_UNIT_LOCATION_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA__ORG_UNIT_LOCATION where ORG_UNIT_LOCATION_HKEY is not null union all
select 'stg2_mt_lnk__uwr_pol_off_oa_address_prop_pv__org_unit_location' as stg2, count(*) as keyed_rows,
       count_if(ORG_UNIT_LOCATION_HKEY <> md5_binary(nullif(upper(trim(cast(ORG_UNIT_LOCATION_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA_ADDRESS_PROP_PV__ORG_UNIT_LOCATION where ORG_UNIT_LOCATION_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_ORG_UNIT) as h1_last, (select max(dbt_run_ts) from HUB_LOCATION) as h2_last)
select count_if(x1.ORG_UNIT_HKEY is null and l.dbt_run_ts >  hr.h1_last) as org_unit_hkey_timing_gap,
       count_if(x1.ORG_UNIT_HKEY is null and l.dbt_run_ts <= hr.h1_last) as org_unit_hkey_real_missing,
       count_if(x2.LOCATION_HKEY is null and l.dbt_run_ts >  hr.h2_last) as location_hkey_timing_gap,
       count_if(x2.LOCATION_HKEY is null and l.dbt_run_ts <= hr.h2_last) as location_hkey_real_missing
  from LNK_ORG_UNIT_LOCATION l cross join hr
  left join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
  left join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_ORG_UNIT -> LNK_ORG_UNIT_LOCATION -> HUB_LOCATION) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as org_unit_bk, x2.parent_bk as location_bk, l.load_datetime
  from LNK_ORG_UNIT_LOCATION l
  join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_ORG_UNIT' as hub, x.record_source, count(*) as hub_keys, count(k.ORG_UNIT_HKEY) as keys_in_link,
       round(100 * count(k.ORG_UNIT_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_ORG_UNIT x left join (select distinct ORG_UNIT_HKEY from LNK_ORG_UNIT_LOCATION) k on k.ORG_UNIT_HKEY = x.ORG_UNIT_HKEY group by 1, 2
union all
select 'HUB_LOCATION', x.record_source, count(*), count(k.LOCATION_HKEY), round(100 * count(k.LOCATION_HKEY) / nullif(count(*), 0), 2)
  from HUB_LOCATION x left join (select distinct LOCATION_HKEY from LNK_ORG_UNIT_LOCATION) k on k.LOCATION_HKEY = x.LOCATION_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many location keys per org_unit key and the reverse (information; check max_fan_out is plausible)
select 'org_unit -> location' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select ORG_UNIT_HKEY, count(distinct LOCATION_HKEY) as n from LNK_ORG_UNIT_LOCATION group by 1)
union all
select 'location -> org_unit', count(*), avg(n), max(n)
  from (select LOCATION_HKEY, count(distinct ORG_UNIT_HKEY) as n from LNK_ORG_UNIT_LOCATION group by 1);
--     top 10 org_unit keys by fan-out (to trace an implausible max)
select x1.parent_bk as org_unit_bk, count(distinct l.LOCATION_HKEY) as location_keys
  from LNK_ORG_UNIT_LOCATION l join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as org_unit_hub_system, x2.record_source as location_hub_system, count(*) as rows_
  from LNK_ORG_UNIT_LOCATION l
  left join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
  left join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_org_unit_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_location_hub
  from LNK_ORG_UNIT_LOCATION l
  join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_ORG_UNIT -> LNK_ORG_UNIT_LOCATION -> HUB_LOCATION;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_ORG_UNIT_LOCATION l join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = l.ORG_UNIT_HKEY join HUB_LOCATION x2 on x2.LOCATION_HKEY = l.LOCATION_HKEY)
select 'stg2_mp_lnk__pd_prop_sp_pv__org_unit_location' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MP_LNK__PD_PROP_SP_PV__ORG_UNIT_LOCATION s
  join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = s.LOCATION_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_mt_lnk__uwr_pol_off_oa__org_unit_location' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA__ORG_UNIT_LOCATION s
  join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = s.LOCATION_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_mt_lnk__uwr_pol_off_oa_address_prop_pv__org_unit_location' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_POL_OFF_OA_ADDRESS_PROP_PV__ORG_UNIT_LOCATION s
  join HUB_ORG_UNIT x1 on x1.ORG_UNIT_HKEY = s.ORG_UNIT_HKEY
  join HUB_LOCATION x2 on x2.LOCATION_HKEY = s.LOCATION_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct ORG_UNIT_LOCATION_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_ORG_UNIT_LOCATION;
-- >>> now run:  dbt run --select lnk_org_unit_location
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_ORG_UNIT_LOCATION where dbt_run_ts = (select max(dbt_run_ts) from LNK_ORG_UNIT_LOCATION);
--    duplicates after rerun: 0 rows expected
select ORG_UNIT_LOCATION_HKEY, count(*) from LNK_ORG_UNIT_LOCATION group by 1 having count(*) > 1;
-- ====================================================================================================
-- 05. lnk_party_document    key: PARTY_DOCUMENT_HKEY    legs: PARTY_HKEY -> HUB_PARTY, DOCUMENT_HKEY -> HUB_DOCUMENT    sources: 4
-- ====================================================================================================
select * from LNK_PARTY_DOCUMENT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct PARTY_DOCUMENT_HKEY) as keys_ from LNK_PARTY_DOCUMENT group by 1;
-- 2. duplicate link key: 0 rows expected
select PARTY_DOCUMENT_HKEY, count(*) from LNK_PARTY_DOCUMENT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_PARTY_DOCUMENT where PARTY_DOCUMENT_HKEY is null or PARTY_HKEY is null or DOCUMENT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select PARTY_DOCUMENT_HKEY, count(distinct PARTY_HKEY, DOCUMENT_HKEY) as combos from LNK_PARTY_DOCUMENT group by 1 having count(distinct PARTY_HKEY, DOCUMENT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select PARTY_HKEY, DOCUMENT_HKEY, count(distinct PARTY_DOCUMENT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_PARTY_DOCUMENT group by 1, 2 having count(distinct PARTY_DOCUMENT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.PARTY_HKEY is null then l.PARTY_HKEY end) as party_hkey_not_in_hub_party,
       count(distinct case when h2.DOCUMENT_HKEY is null then l.DOCUMENT_HKEY end) as document_hkey_not_in_hub_document
  from LNK_PARTY_DOCUMENT l
  left join HUB_PARTY h1 on h1.PARTY_HKEY = l.PARTY_HKEY
  left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.PARTY_DOCUMENT_HKEY, iff(h1.PARTY_HKEY is null, 'PARTY_HKEY not in HUB_PARTY', 'DOCUMENT_HKEY not in HUB_DOCUMENT') as why, l.load_datetime
  from LNK_PARTY_DOCUMENT l left join HUB_PARTY h1 on h1.PARTY_HKEY = l.PARTY_HKEY left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 where h1.PARTY_HKEY is null or h2.DOCUMENT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_op_lnk__bjaz_t_kyc_ocr__party_document' as stg2, count(distinct s.PARTY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.PARTY_DOCUMENT_HKEY is null then s.PARTY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__PARTY_DOCUMENT s left join LNK_PARTY_DOCUMENT l on l.PARTY_DOCUMENT_HKEY = s.PARTY_DOCUMENT_HKEY where s.PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__party_document' as stg2, count(distinct s.PARTY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.PARTY_DOCUMENT_HKEY is null then s.PARTY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__PARTY_DOCUMENT s left join LNK_PARTY_DOCUMENT l on l.PARTY_DOCUMENT_HKEY = s.PARTY_DOCUMENT_HKEY where s.PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__party_document' as stg2, count(distinct s.PARTY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.PARTY_DOCUMENT_HKEY is null then s.PARTY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__PARTY_DOCUMENT s left join LNK_PARTY_DOCUMENT l on l.PARTY_DOCUMENT_HKEY = s.PARTY_DOCUMENT_HKEY where s.PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_qpd__party_document' as stg2, count(distinct s.PARTY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.PARTY_DOCUMENT_HKEY is null then s.PARTY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD__PARTY_DOCUMENT s left join LNK_PARTY_DOCUMENT l on l.PARTY_DOCUMENT_HKEY = s.PARTY_DOCUMENT_HKEY where s.PARTY_DOCUMENT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__party_document' as stg2, count(*) as rows_, count_if(PARTY_DOCUMENT_HKEY is null) as null_link_key, count_if(PARTY_HKEY is null) as null_party_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__PARTY_DOCUMENT union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__party_document' as stg2, count(*) as rows_, count_if(PARTY_DOCUMENT_HKEY is null) as null_link_key, count_if(PARTY_HKEY is null) as null_party_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__PARTY_DOCUMENT union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__party_document' as stg2, count(*) as rows_, count_if(PARTY_DOCUMENT_HKEY is null) as null_link_key, count_if(PARTY_HKEY is null) as null_party_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__PARTY_DOCUMENT union all
select 'stg2_mt_lnk__uwr_qpd__party_document' as stg2, count(*) as rows_, count_if(PARTY_DOCUMENT_HKEY is null) as null_link_key, count_if(PARTY_HKEY is null) as null_party_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD__PARTY_DOCUMENT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_PARTY_DOCUMENT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_PARTY_DOCUMENT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(PARTY_DOCUMENT_HKEY) <> 16) as bad_party_document_hkey, count_if(length(PARTY_HKEY) <> 16) as bad_party_hkey,
       count_if(length(DOCUMENT_HKEY) <> 16) as bad_document_hkey from LNK_PARTY_DOCUMENT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__party_document' as stg2, count(*) as keyed_rows,
       count_if(PARTY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(PARTY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__PARTY_DOCUMENT where PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__party_document' as stg2, count(*) as keyed_rows,
       count_if(PARTY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(PARTY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__PARTY_DOCUMENT where PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__party_document' as stg2, count(*) as keyed_rows,
       count_if(PARTY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(PARTY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__PARTY_DOCUMENT where PARTY_DOCUMENT_HKEY is not null union all
select 'stg2_mt_lnk__uwr_qpd__party_document' as stg2, count(*) as keyed_rows,
       count_if(PARTY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(PARTY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD__PARTY_DOCUMENT where PARTY_DOCUMENT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_PARTY) as h1_last, (select max(dbt_run_ts) from HUB_DOCUMENT) as h2_last)
select count_if(x1.PARTY_HKEY is null and l.dbt_run_ts >  hr.h1_last) as party_hkey_timing_gap,
       count_if(x1.PARTY_HKEY is null and l.dbt_run_ts <= hr.h1_last) as party_hkey_real_missing,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as document_hkey_timing_gap,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as document_hkey_real_missing
  from LNK_PARTY_DOCUMENT l cross join hr
  left join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_PARTY -> LNK_PARTY_DOCUMENT -> HUB_DOCUMENT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as party_bk, x2.parent_bk as document_bk, l.load_datetime
  from LNK_PARTY_DOCUMENT l
  join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_PARTY' as hub, x.record_source, count(*) as hub_keys, count(k.PARTY_HKEY) as keys_in_link,
       round(100 * count(k.PARTY_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_PARTY x left join (select distinct PARTY_HKEY from LNK_PARTY_DOCUMENT) k on k.PARTY_HKEY = x.PARTY_HKEY group by 1, 2
union all
select 'HUB_DOCUMENT', x.record_source, count(*), count(k.DOCUMENT_HKEY), round(100 * count(k.DOCUMENT_HKEY) / nullif(count(*), 0), 2)
  from HUB_DOCUMENT x left join (select distinct DOCUMENT_HKEY from LNK_PARTY_DOCUMENT) k on k.DOCUMENT_HKEY = x.DOCUMENT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many document keys per party key and the reverse (information; check max_fan_out is plausible)
select 'party -> document' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select PARTY_HKEY, count(distinct DOCUMENT_HKEY) as n from LNK_PARTY_DOCUMENT group by 1)
union all
select 'document -> party', count(*), avg(n), max(n)
  from (select DOCUMENT_HKEY, count(distinct PARTY_HKEY) as n from LNK_PARTY_DOCUMENT group by 1);
--     top 10 party keys by fan-out (to trace an implausible max)
select x1.parent_bk as party_bk, count(distinct l.DOCUMENT_HKEY) as document_keys
  from LNK_PARTY_DOCUMENT l join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as party_hub_system, x2.record_source as document_hub_system, count(*) as rows_
  from LNK_PARTY_DOCUMENT l
  left join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_party_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_document_hub
  from LNK_PARTY_DOCUMENT l
  join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_PARTY -> LNK_PARTY_DOCUMENT -> HUB_DOCUMENT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_PARTY_DOCUMENT l join HUB_PARTY x1 on x1.PARTY_HKEY = l.PARTY_HKEY join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__party_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__PARTY_DOCUMENT s
  join HUB_PARTY x1 on x1.PARTY_HKEY = s.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__party_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__PARTY_DOCUMENT s
  join HUB_PARTY x1 on x1.PARTY_HKEY = s.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__party_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__PARTY_DOCUMENT s
  join HUB_PARTY x1 on x1.PARTY_HKEY = s.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_mt_lnk__uwr_qpd__party_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_MT_LNK__UWR_QPD__PARTY_DOCUMENT s
  join HUB_PARTY x1 on x1.PARTY_HKEY = s.PARTY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_PARTY_DOCUMENT;
-- >>> now run:  dbt run --select lnk_party_document
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_PARTY_DOCUMENT where dbt_run_ts = (select max(dbt_run_ts) from LNK_PARTY_DOCUMENT);
--    duplicates after rerun: 0 rows expected
select PARTY_DOCUMENT_HKEY, count(*) from LNK_PARTY_DOCUMENT group by 1 having count(*) > 1;
-- ====================================================================================================
-- 06. lnk_policy_document    key: POLICY_DOCUMENT_HKEY    legs: POLICY_HKEY -> HUB_POLICY, DOCUMENT_HKEY -> HUB_DOCUMENT    sources: 3
-- ====================================================================================================
select * from LNK_POLICY_DOCUMENT limit 100;
-- 1. rows per system: OPUS / MAXIMUS
select record_source, count(*) as rows_, count(distinct POLICY_DOCUMENT_HKEY) as keys_ from LNK_POLICY_DOCUMENT group by 1;
-- 2. duplicate link key: 0 rows expected
select POLICY_DOCUMENT_HKEY, count(*) from LNK_POLICY_DOCUMENT group by 1 having count(*) > 1;
-- 3. NULL link key or NULL leg: 0 rows expected
select * from LNK_POLICY_DOCUMENT where POLICY_DOCUMENT_HKEY is null or POLICY_HKEY is null or DOCUMENT_HKEY is null limit 100;
-- 4. one link key with more than one leg pair: 0 rows expected
select POLICY_DOCUMENT_HKEY, count(distinct POLICY_HKEY, DOCUMENT_HKEY) as combos from LNK_POLICY_DOCUMENT group by 1 having count(distinct POLICY_HKEY, DOCUMENT_HKEY) > 1;
-- 5. same leg pair under more than one link key (key built differently across sources): 0 rows expected
select POLICY_HKEY, DOCUMENT_HKEY, count(distinct POLICY_DOCUMENT_HKEY) as link_keys, listagg(distinct record_source, ', ') as systems from LNK_POLICY_DOCUMENT group by 1, 2 having count(distinct POLICY_DOCUMENT_HKEY) > 1 limit 100;
-- 6. orphan legs: 0 expected in both columns
select count(distinct case when h1.POLICY_HKEY is null then l.POLICY_HKEY end) as policy_hkey_not_in_hub_policy,
       count(distinct case when h2.DOCUMENT_HKEY is null then l.DOCUMENT_HKEY end) as document_hkey_not_in_hub_document
  from LNK_POLICY_DOCUMENT l
  left join HUB_POLICY h1 on h1.POLICY_HKEY = l.POLICY_HKEY
  left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
--    orphan sample (to trace): 0 rows expected
select l.record_source, l.POLICY_DOCUMENT_HKEY, iff(h1.POLICY_HKEY is null, 'POLICY_HKEY not in HUB_POLICY', 'DOCUMENT_HKEY not in HUB_DOCUMENT') as why, l.load_datetime
  from LNK_POLICY_DOCUMENT l left join HUB_POLICY h1 on h1.POLICY_HKEY = l.POLICY_HKEY left join HUB_DOCUMENT h2 on h2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 where h1.POLICY_HKEY is null or h2.DOCUMENT_HKEY is null limit 100;
-- 7. every stg2 key loaded into the link: missing_in_link = 0 for each source
select 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_document' as stg2, count(distinct s.POLICY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.POLICY_DOCUMENT_HKEY is null then s.POLICY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__POLICY_DOCUMENT s left join LNK_POLICY_DOCUMENT l on l.POLICY_DOCUMENT_HKEY = s.POLICY_DOCUMENT_HKEY where s.POLICY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_document' as stg2, count(distinct s.POLICY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.POLICY_DOCUMENT_HKEY is null then s.POLICY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__POLICY_DOCUMENT s left join LNK_POLICY_DOCUMENT l on l.POLICY_DOCUMENT_HKEY = s.POLICY_DOCUMENT_HKEY where s.POLICY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_document' as stg2, count(distinct s.POLICY_DOCUMENT_HKEY) as stg2_keys, count(distinct case when l.POLICY_DOCUMENT_HKEY is null then s.POLICY_DOCUMENT_HKEY end) as missing_in_link
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__POLICY_DOCUMENT s left join LNK_POLICY_DOCUMENT l on l.POLICY_DOCUMENT_HKEY = s.POLICY_DOCUMENT_HKEY where s.POLICY_DOCUMENT_HKEY is not null;
-- 8. stg2 rows dropped because a key is NULL (information: a high share means data is missing from the link)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_document' as stg2, count(*) as rows_, count_if(POLICY_DOCUMENT_HKEY is null) as null_link_key, count_if(POLICY_HKEY is null) as null_policy_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__POLICY_DOCUMENT union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_document' as stg2, count(*) as rows_, count_if(POLICY_DOCUMENT_HKEY is null) as null_link_key, count_if(POLICY_HKEY is null) as null_policy_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__POLICY_DOCUMENT union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_document' as stg2, count(*) as rows_, count_if(POLICY_DOCUMENT_HKEY is null) as null_link_key, count_if(POLICY_HKEY is null) as null_policy_hkey, count_if(DOCUMENT_HKEY is null) as null_document_hkey
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__POLICY_DOCUMENT;
-- 9. link not empty: rows_ > 0
select count(*) as rows_ from LNK_POLICY_DOCUMENT;
-- 10. LOAD_DATETIME / RECORD_SOURCE filled and RECORD_SOURCE is OPUS or MAXIMUS: all three counts 0
select count_if(load_datetime is null) as null_load_datetime, count_if(record_source is null) as null_record_source,
       count_if(record_source not in ('OPUS', 'MAXIMUS')) as bad_record_source from LNK_POLICY_DOCUMENT;
-- 11. hash keys are 16-byte MD5 values: all three counts 0
select count_if(length(POLICY_DOCUMENT_HKEY) <> 16) as bad_policy_document_hkey, count_if(length(POLICY_HKEY) <> 16) as bad_policy_hkey,
       count_if(length(DOCUMENT_HKEY) <> 16) as bad_document_hkey from LNK_POLICY_DOCUMENT;
-- 12. link key recomputed from the NK in each stg2 source: mismatches = 0 for each source
--     (a mismatch means the stg2 hashes something other than its NK, e.g. a stale view or a changed hash setting)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_document' as stg2, count(*) as keyed_rows,
       count_if(POLICY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(POLICY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__POLICY_DOCUMENT where POLICY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_document' as stg2, count(*) as keyed_rows,
       count_if(POLICY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(POLICY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__POLICY_DOCUMENT where POLICY_DOCUMENT_HKEY is not null union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_document' as stg2, count(*) as keyed_rows,
       count_if(POLICY_DOCUMENT_HKEY <> md5_binary(nullif(upper(trim(cast(POLICY_DOCUMENT_NK as varchar))), ''))) as mismatches
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__POLICY_DOCUMENT where POLICY_DOCUMENT_HKEY is not null;
-- 13. orphan legs by load order: timing_gap = the link row loaded after the hub's last run (rerun the hub);
--     real_missing = the hub ran after the link row and still lacks the key (a key problem). 0 expected in both.
with hr as (select (select max(dbt_run_ts) from HUB_POLICY) as h1_last, (select max(dbt_run_ts) from HUB_DOCUMENT) as h2_last)
select count_if(x1.POLICY_HKEY is null and l.dbt_run_ts >  hr.h1_last) as policy_hkey_timing_gap,
       count_if(x1.POLICY_HKEY is null and l.dbt_run_ts <= hr.h1_last) as policy_hkey_real_missing,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts >  hr.h2_last) as document_hkey_timing_gap,
       count_if(x2.DOCUMENT_HKEY is null and l.dbt_run_ts <= hr.h2_last) as document_hkey_real_missing
  from LNK_POLICY_DOCUMENT l cross join hr
  left join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- ---- H. HUB -> LINK -> HUB (HUB_POLICY -> LNK_POLICY_DOCUMENT -> HUB_DOCUMENT) ------------------------------------------
-- H1. business-key round trip: readable pairs, eyeball against the source (information)
select l.record_source, x1.parent_bk as policy_bk, x2.parent_bk as document_bk, l.load_datetime
  from LNK_POLICY_DOCUMENT l
  join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 limit 50;
-- H2. hub coverage: share of each hub's keys that take part in the link, per system (information;
--     a 0 or very low share for a system that should feed the link points to a key-format mismatch)
select 'HUB_POLICY' as hub, x.record_source, count(*) as hub_keys, count(k.POLICY_HKEY) as keys_in_link,
       round(100 * count(k.POLICY_HKEY) / nullif(count(*), 0), 2) as pct_in_link
  from HUB_POLICY x left join (select distinct POLICY_HKEY from LNK_POLICY_DOCUMENT) k on k.POLICY_HKEY = x.POLICY_HKEY group by 1, 2
union all
select 'HUB_DOCUMENT', x.record_source, count(*), count(k.DOCUMENT_HKEY), round(100 * count(k.DOCUMENT_HKEY) / nullif(count(*), 0), 2)
  from HUB_DOCUMENT x left join (select distinct DOCUMENT_HKEY from LNK_POLICY_DOCUMENT) k on k.DOCUMENT_HKEY = x.DOCUMENT_HKEY group by 1, 2
 order by 1, 2;
-- H3. fan-out per leg key: how many document keys per policy key and the reverse (information; check max_fan_out is plausible)
select 'policy -> document' as direction, count(*) as leg_keys, avg(n) as avg_fan_out, max(n) as max_fan_out
  from (select POLICY_HKEY, count(distinct DOCUMENT_HKEY) as n from LNK_POLICY_DOCUMENT group by 1)
union all
select 'document -> policy', count(*), avg(n), max(n)
  from (select DOCUMENT_HKEY, count(distinct POLICY_HKEY) as n from LNK_POLICY_DOCUMENT group by 1);
--     top 10 policy keys by fan-out (to trace an implausible max)
select x1.parent_bk as policy_bk, count(distinct l.DOCUMENT_HKEY) as document_keys
  from LNK_POLICY_DOCUMENT l join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY
 group by 1 order by 2 desc limit 10;
-- H4. link system vs hub system of each leg: a link row from one system pointing at a hub key first loaded by the
--     other system (information; expected only where the same business key exists in both systems)
select l.record_source as link_system, x1.record_source as policy_hub_system, x2.record_source as document_hub_system, count(*) as rows_
  from LNK_POLICY_DOCUMENT l
  left join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY
  left join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY
 group by 1, 2, 3 order by 1, 2, 3;
-- H5. link row first seen before one of its hub keys (relation recorded before the key itself): 0 expected
select count_if(l.load_datetime < x1.load_datetime) as before_policy_hub,
       count_if(l.load_datetime < x2.load_datetime) as before_document_hub
  from LNK_POLICY_DOCUMENT l
  join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY;
-- H6. end to end: every business-key pair a stg2 source delivers is reachable via HUB_POLICY -> LNK_POLICY_DOCUMENT -> HUB_DOCUMENT;
--     missing_pairs = 0 for each source (pairs whose leg keys are not in the hubs are counted in check 6 / 13)
with lk as (
  select distinct x1.parent_bk as bk1, x2.parent_bk as bk2
    from LNK_POLICY_DOCUMENT l join HUB_POLICY x1 on x1.POLICY_HKEY = l.POLICY_HKEY join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = l.DOCUMENT_HKEY)
select 'stg2_op_lnk__bjaz_t_kyc_ocr__policy_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_OCR__POLICY_DOCUMENT s
  join HUB_POLICY x1 on x1.POLICY_HKEY = s.POLICY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_op_lnk__bjaz_t_kyc_poa_document__policy_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POA_DOCUMENT__POLICY_DOCUMENT s
  join HUB_POLICY x1 on x1.POLICY_HKEY = s.POLICY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk union all
select 'stg2_op_lnk__bjaz_t_kyc_poi_document__policy_document' as stg2, count(distinct x1.parent_bk, x2.parent_bk) as stg2_pairs,
       count(distinct case when lk.bk1 is null then x1.parent_bk || '|' || x2.parent_bk end) as missing_pairs
  from INTERMEDIATE.STG2_OP_LNK__BJAZ_T_KYC_POI_DOCUMENT__POLICY_DOCUMENT s
  join HUB_POLICY x1 on x1.POLICY_HKEY = s.POLICY_HKEY
  join HUB_DOCUMENT x2 on x2.DOCUMENT_HKEY = s.DOCUMENT_HKEY
  left join lk on lk.bk1 = x1.parent_bk and lk.bk2 = x2.parent_bk;
-- 14. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_POLICY_DOCUMENT;
-- >>> now run:  dbt run --select lnk_policy_document
-- 15. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_POLICY_DOCUMENT where dbt_run_ts = (select max(dbt_run_ts) from LNK_POLICY_DOCUMENT);
--    duplicates after rerun: 0 rows expected
select POLICY_DOCUMENT_HKEY, count(*) from LNK_POLICY_DOCUMENT group by 1 having count(*) > 1;
