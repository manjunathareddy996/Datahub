-- Validation script (manju): 6 links. Run each block top to bottom in the Snowflake worksheet. Expected result is in each comment.
-- A link holds ONE row per link key (<LINK>_HKEY) with its leg hash keys. Checks per link:
--   1 rows per system   2 duplicate link key   3 NULL link key / NULL leg   4 one link key -> one leg combination
--   5 one leg combination -> one link key (key built in a different order in some source)   6 every leg in its hub (orphans)
--   7 every stg2 key loaded into the link   8 stg2 rows dropped for a NULL key   9-10 incremental before / after rerun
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
-- 4. one link key with more than one leg combination: 0 rows expected
select AGREEMENT_PARTY_HKEY, count(distinct AGREEMENT_HKEY, PARTY_HKEY) as combos from LNK_AGREEMENT_PARTY group by 1 having count(distinct AGREEMENT_HKEY, PARTY_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct AGREEMENT_PARTY_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_AGREEMENT_PARTY;
-- >>> now run:  dbt run --select lnk_agreement_party
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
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
-- 4. one link key with more than one leg combination: 0 rows expected
select CHANNEL_ORG_UNIT_HKEY, count(distinct DISTRIBUTION_CHANNEL_HKEY, ORG_UNIT_HKEY) as combos from LNK_CHANNEL_ORG_UNIT group by 1 having count(distinct DISTRIBUTION_CHANNEL_HKEY, ORG_UNIT_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CHANNEL_ORG_UNIT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CHANNEL_ORG_UNIT;
-- >>> now run:  dbt run --select lnk_channel_org_unit
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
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
-- 4. one link key with more than one leg combination: 0 rows expected
select CLAIM_RISK_OBJECT_HKEY, count(distinct CLAIM_HKEY, RISK_OBJECT_HKEY) as combos from LNK_CLAIM_RISK_OBJECT group by 1 having count(distinct CLAIM_HKEY, RISK_OBJECT_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_RISK_OBJECT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_CLAIM_RISK_OBJECT;
-- >>> now run:  dbt run --select lnk_claim_risk_object
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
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
-- 4. one link key with more than one leg combination: 0 rows expected
select ORG_UNIT_LOCATION_HKEY, count(distinct ORG_UNIT_HKEY, LOCATION_HKEY) as combos from LNK_ORG_UNIT_LOCATION group by 1 having count(distinct ORG_UNIT_HKEY, LOCATION_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct ORG_UNIT_LOCATION_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_ORG_UNIT_LOCATION;
-- >>> now run:  dbt run --select lnk_org_unit_location
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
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
-- 4. one link key with more than one leg combination: 0 rows expected
select PARTY_DOCUMENT_HKEY, count(distinct PARTY_HKEY, DOCUMENT_HKEY) as combos from LNK_PARTY_DOCUMENT group by 1 having count(distinct PARTY_HKEY, DOCUMENT_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_PARTY_DOCUMENT;
-- >>> now run:  dbt run --select lnk_party_document
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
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
-- 4. one link key with more than one leg combination: 0 rows expected
select POLICY_DOCUMENT_HKEY, count(distinct POLICY_HKEY, DOCUMENT_HKEY) as combos from LNK_POLICY_DOCUMENT group by 1 having count(distinct POLICY_HKEY, DOCUMENT_HKEY) > 1;
-- 5. same leg combination under more than one link key (key built differently across sources): 0 rows expected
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
-- 9. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_DOCUMENT_HKEY) as keys_before, max(dbt_run_ts) as last_run from LNK_POLICY_DOCUMENT;
-- >>> now run:  dbt run --select lnk_policy_document
-- 10. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from LNK_POLICY_DOCUMENT where dbt_run_ts = (select max(dbt_run_ts) from LNK_POLICY_DOCUMENT);
--    duplicates after rerun: 0 rows expected
select POLICY_DOCUMENT_HKEY, count(*) from LNK_POLICY_DOCUMENT group by 1 having count(*) > 1;
