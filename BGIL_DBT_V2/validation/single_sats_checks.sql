-- Validation script: 42 single (standard automate_dv.sat) sats from the review list.
-- Run each block top to bottom in the Snowflake worksheet. Expected result is in each comment.
-- Duplicate check = same key + same LOAD_DATETIME (a key with history has many rows; that is correct).
-- Incremental: step 7 before the dbt rerun, step 8 after it.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;

-- ====================================================================================================
-- 01. sat_assessment_header    key: ASSESSMENT_SYSTEM_HKEY    hub: HUB_ASSESSMENT
-- ====================================================================================================
select * from sat_assessment_header limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct ASSESSMENT_SYSTEM_HKEY) as keys_ from sat_assessment_header group by 1;
-- 2. duplicate key + load time: 0 rows expected
select ASSESSMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_assessment_header group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select ASSESSMENT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by ASSESSMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_assessment_header) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_assessment_header');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_assessment_header');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_assessment_header');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct ASSESSMENT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_assessment_header;
-- >>> now run:  dbt run --select sat_assessment_header
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_assessment_header where dbt_run_ts = (select max(dbt_run_ts) from sat_assessment_header);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select ASSESSMENT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by ASSESSMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_assessment_header) where dbt_run_ts = (select max(dbt_run_ts) from sat_assessment_header) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select ASSESSMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_assessment_header group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 02. sat_claim_fraud    key: CLAIM_SYSTEM_HKEY    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_claim_fraud limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_fraud group by 1;
-- 2. duplicate key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_fraud group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_fraud) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_fraud');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_fraud');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_fraud');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_claim_fraud;
-- >>> now run:  dbt run --select sat_claim_fraud
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_claim_fraud where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_fraud);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_fraud) where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_fraud) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_fraud group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 03. sat_claim_pa_detail    key: CLAIM_SYSTEM_HKEY    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_claim_pa_detail limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_pa_detail group by 1;
-- 2. duplicate key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_pa_detail group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_pa_detail) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_pa_detail');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_pa_detail');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_pa_detail');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_claim_pa_detail;
-- >>> now run:  dbt run --select sat_claim_pa_detail
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_claim_pa_detail where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_pa_detail);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_pa_detail) where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_pa_detail) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_pa_detail group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 04. sat_claim_sla_tracking    key: CLAIM_SYSTEM_HKEY    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_claim_sla_tracking limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_sla_tracking group by 1;
-- 2. duplicate key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_sla_tracking group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_sla_tracking) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_sla_tracking');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_sla_tracking');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_sla_tracking');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_claim_sla_tracking;
-- >>> now run:  dbt run --select sat_claim_sla_tracking
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_claim_sla_tracking where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_sla_tracking);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_sla_tracking) where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_sla_tracking) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_sla_tracking group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 05. sat_common_address    key: LOCATION_SYSTEM_HKEY    hub: HUB_LOCATION
-- NOTE: still fails: COALESCE fix pending in stitch_common_address_op / _mt
-- ====================================================================================================
select * from sat_common_address limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct LOCATION_SYSTEM_HKEY) as keys_ from sat_common_address group by 1;
-- 2. duplicate key + load time: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_address group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_address) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_address');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_address');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_address');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct LOCATION_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_common_address;
-- >>> now run:  dbt run --select sat_common_address
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_common_address where dbt_run_ts = (select max(dbt_run_ts) from sat_common_address);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_address) where dbt_run_ts = (select max(dbt_run_ts) from sat_common_address) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_address group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 06. sat_common_admin_geography    key: LOCATION_SYSTEM_HKEY    hub: HUB_LOCATION
-- ====================================================================================================
select * from sat_common_admin_geography limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct LOCATION_SYSTEM_HKEY) as keys_ from sat_common_admin_geography group by 1;
-- 2. duplicate key + load time: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_admin_geography group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_admin_geography) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_admin_geography');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_admin_geography');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_admin_geography');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct LOCATION_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_common_admin_geography;
-- >>> now run:  dbt run --select sat_common_admin_geography
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_common_admin_geography where dbt_run_ts = (select max(dbt_run_ts) from sat_common_admin_geography);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_admin_geography) where dbt_run_ts = (select max(dbt_run_ts) from sat_common_admin_geography) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_admin_geography group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 07. sat_common_geo    key: LOCATION_SYSTEM_HKEY    hub: HUB_LOCATION
-- NOTE: still fails: ALTITUDE missing in a stale lob sat table (full-refresh pending)
-- ====================================================================================================
select * from sat_common_geo limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct LOCATION_SYSTEM_HKEY) as keys_ from sat_common_geo group by 1;
-- 2. duplicate key + load time: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_geo group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_geo) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_geo');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_geo');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_geo');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct LOCATION_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_common_geo;
-- >>> now run:  dbt run --select sat_common_geo
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_common_geo where dbt_run_ts = (select max(dbt_run_ts) from sat_common_geo);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_geo) where dbt_run_ts = (select max(dbt_run_ts) from sat_common_geo) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_geo group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 08. sat_common_lifecycle    key: POLICY_SYSTEM_HKEY    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_common_lifecycle limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_common_lifecycle group by 1;
-- 2. duplicate key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_common_lifecycle group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_lifecycle) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_lifecycle');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_lifecycle');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_lifecycle');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_common_lifecycle;
-- >>> now run:  dbt run --select sat_common_lifecycle
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_common_lifecycle where dbt_run_ts = (select max(dbt_run_ts) from sat_common_lifecycle);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_lifecycle) where dbt_run_ts = (select max(dbt_run_ts) from sat_common_lifecycle) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_common_lifecycle group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 09. sat_fin_receipt    key: FINANCIAL_TRANSACTION_SYSTEM_HKEY    hub: HUB_FINANCIAL_TRANSACTION
-- ====================================================================================================
select * from sat_fin_receipt limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_ from sat_fin_receipt group by 1;
-- 2. duplicate key + load time: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, count(*) from sat_fin_receipt group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_fin_receipt) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_fin_receipt');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_fin_receipt');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_fin_receipt');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_fin_receipt;
-- >>> now run:  dbt run --select sat_fin_receipt
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_fin_receipt where dbt_run_ts = (select max(dbt_run_ts) from sat_fin_receipt);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_fin_receipt) where dbt_run_ts = (select max(dbt_run_ts) from sat_fin_receipt) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, count(*) from sat_fin_receipt group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 10. sat_instrument_definition    key: PAYMENT_INSTRUMENT_SYSTEM_HKEY    hub: HUB_PAYMENT_INSTRUMENT
-- ====================================================================================================
select * from sat_instrument_definition limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PAYMENT_INSTRUMENT_SYSTEM_HKEY) as keys_ from sat_instrument_definition group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PAYMENT_INSTRUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_instrument_definition group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PAYMENT_INSTRUMENT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PAYMENT_INSTRUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_instrument_definition) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_instrument_definition');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_instrument_definition');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_instrument_definition');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PAYMENT_INSTRUMENT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_instrument_definition;
-- >>> now run:  dbt run --select sat_instrument_definition
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_instrument_definition where dbt_run_ts = (select max(dbt_run_ts) from sat_instrument_definition);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PAYMENT_INSTRUMENT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PAYMENT_INSTRUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_instrument_definition) where dbt_run_ts = (select max(dbt_run_ts) from sat_instrument_definition) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PAYMENT_INSTRUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_instrument_definition group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 11. sat_lnk_role_customer    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_lnk_role_customer limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_lnk_role_customer group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_lnk_role_customer group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_lnk_role_customer) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_lnk_role_customer');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_lnk_role_customer');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_customer');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_lnk_role_customer;
-- >>> now run:  dbt run --select sat_lnk_role_customer
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_lnk_role_customer where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_role_customer);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_lnk_role_customer) where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_role_customer) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_lnk_role_customer group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 12. sat_lnk_role_investigator    key: PARTY_ROLE_SYSTEM_HKEY    hub: none (orphan check returns SKIPPED)
-- ====================================================================================================
select * from sat_lnk_role_investigator limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_ROLE_SYSTEM_HKEY) as keys_ from sat_lnk_role_investigator group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_ROLE_SYSTEM_HKEY, load_datetime, count(*) from sat_lnk_role_investigator group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_ROLE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_ROLE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_lnk_role_investigator) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_lnk_role_investigator');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_lnk_role_investigator');
-- 6. orphan check: PASS (SKIPPED: no hub)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_investigator');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_ROLE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_lnk_role_investigator;
-- >>> now run:  dbt run --select sat_lnk_role_investigator
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_lnk_role_investigator where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_role_investigator);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_ROLE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_ROLE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_lnk_role_investigator) where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_role_investigator) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_ROLE_SYSTEM_HKEY, load_datetime, count(*) from sat_lnk_role_investigator group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 13. sat_org_unit_licence    key: ORG_UNIT_SYSTEM_HKEY    hub: HUB_ORG_UNIT
-- ====================================================================================================
select * from sat_org_unit_licence limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct ORG_UNIT_SYSTEM_HKEY) as keys_ from sat_org_unit_licence group by 1;
-- 2. duplicate key + load time: 0 rows expected
select ORG_UNIT_SYSTEM_HKEY, load_datetime, count(*) from sat_org_unit_licence group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select ORG_UNIT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by ORG_UNIT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_org_unit_licence) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_org_unit_licence');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_org_unit_licence');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_org_unit_licence');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct ORG_UNIT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_org_unit_licence;
-- >>> now run:  dbt run --select sat_org_unit_licence
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_org_unit_licence where dbt_run_ts = (select max(dbt_run_ts) from sat_org_unit_licence);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select ORG_UNIT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by ORG_UNIT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_org_unit_licence) where dbt_run_ts = (select max(dbt_run_ts) from sat_org_unit_licence) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select ORG_UNIT_SYSTEM_HKEY, load_datetime, count(*) from sat_org_unit_licence group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 14. sat_party_employment    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_employment limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_employment group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_employment group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_employment) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_employment');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_employment');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_employment');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_employment;
-- >>> now run:  dbt run --select sat_party_employment
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_employment where dbt_run_ts = (select max(dbt_run_ts) from sat_party_employment);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_employment) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_employment) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_employment group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 15. sat_party_group_census    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_group_census limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_group_census group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_group_census group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_group_census) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_group_census');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_group_census');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_group_census');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_group_census;
-- >>> now run:  dbt run --select sat_party_group_census
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_group_census where dbt_run_ts = (select max(dbt_run_ts) from sat_party_group_census);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_group_census) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_group_census) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_group_census group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 16. sat_party_individual_demographics    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_individual_demographics limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_individual_demographics group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_individual_demographics group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_individual_demographics) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_individual_demographics');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_individual_demographics');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_individual_demographics');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_individual_demographics;
-- >>> now run:  dbt run --select sat_party_individual_demographics
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_individual_demographics where dbt_run_ts = (select max(dbt_run_ts) from sat_party_individual_demographics);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_individual_demographics) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_individual_demographics) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_individual_demographics group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 17. sat_party_organisation_profile    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_organisation_profile limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_organisation_profile group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_organisation_profile group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_organisation_profile) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_organisation_profile');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_organisation_profile');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_organisation_profile');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_organisation_profile;
-- >>> now run:  dbt run --select sat_party_organisation_profile
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_organisation_profile where dbt_run_ts = (select max(dbt_run_ts) from sat_party_organisation_profile);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_organisation_profile) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_organisation_profile) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_organisation_profile group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 18. sat_party_payout_profile    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_payout_profile limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_payout_profile group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_payout_profile group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_payout_profile) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_payout_profile');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_payout_profile');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_payout_profile');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_payout_profile;
-- >>> now run:  dbt run --select sat_party_payout_profile
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_payout_profile where dbt_run_ts = (select max(dbt_run_ts) from sat_party_payout_profile);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_payout_profile) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_payout_profile) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_payout_profile group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 19. sat_policy_bonus_tracking    key: POLICY_SYSTEM_HKEY    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_policy_bonus_tracking limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_policy_bonus_tracking group by 1;
-- 2. duplicate key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_bonus_tracking group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_bonus_tracking) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_bonus_tracking');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_bonus_tracking');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_bonus_tracking');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_policy_bonus_tracking;
-- >>> now run:  dbt run --select sat_policy_bonus_tracking
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_policy_bonus_tracking where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_bonus_tracking);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_bonus_tracking) where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_bonus_tracking) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_bonus_tracking group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 20. sat_policy_portability_migration    key: POLICY_SYSTEM_HKEY    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_policy_portability_migration limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_policy_portability_migration group by 1;
-- 2. duplicate key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_portability_migration group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_portability_migration) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_portability_migration');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_portability_migration');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_portability_migration');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_policy_portability_migration;
-- >>> now run:  dbt run --select sat_policy_portability_migration
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_policy_portability_migration where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_portability_migration);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_portability_migration) where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_portability_migration) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_portability_migration group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 21. sat_product_rating_structure    key: PRODUCT_SYSTEM_HKEY    hub: HUB_PRODUCT
-- ====================================================================================================
select * from sat_product_rating_structure limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PRODUCT_SYSTEM_HKEY) as keys_ from sat_product_rating_structure group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PRODUCT_SYSTEM_HKEY, load_datetime, count(*) from sat_product_rating_structure group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_product_rating_structure) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_product_rating_structure');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_product_rating_structure');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_product_rating_structure');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PRODUCT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_product_rating_structure;
-- >>> now run:  dbt run --select sat_product_rating_structure
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_product_rating_structure where dbt_run_ts = (select max(dbt_run_ts) from sat_product_rating_structure);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_product_rating_structure) where dbt_run_ts = (select max(dbt_run_ts) from sat_product_rating_structure) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PRODUCT_SYSTEM_HKEY, load_datetime, count(*) from sat_product_rating_structure group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 22. sat_provider_quality    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_provider_quality limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_provider_quality group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_provider_quality group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_provider_quality) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_provider_quality');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_provider_quality');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_provider_quality');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_provider_quality;
-- >>> now run:  dbt run --select sat_provider_quality
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_provider_quality where dbt_run_ts = (select max(dbt_run_ts) from sat_provider_quality);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_provider_quality) where dbt_run_ts = (select max(dbt_run_ts) from sat_provider_quality) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_provider_quality group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 23. sat_quote_header    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_quote_header limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_quote_header group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_quote_header group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_quote_header) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_quote_header');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_quote_header');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_quote_header');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_quote_header;
-- >>> now run:  dbt run --select sat_quote_header
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_quote_header where dbt_run_ts = (select max(dbt_run_ts) from sat_quote_header);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_quote_header) where dbt_run_ts = (select max(dbt_run_ts) from sat_quote_header) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_quote_header group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 24. sat_risk_motor_vehicle    key: RISK_OBJECT_SYSTEM_HKEY    hub: HUB_RISK_OBJECT
-- ====================================================================================================
select * from sat_risk_motor_vehicle limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_risk_motor_vehicle group by 1;
-- 2. duplicate key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_risk_motor_vehicle group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_risk_motor_vehicle) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_risk_motor_vehicle');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_risk_motor_vehicle');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_risk_motor_vehicle');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_risk_motor_vehicle;
-- >>> now run:  dbt run --select sat_risk_motor_vehicle
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_risk_motor_vehicle where dbt_run_ts = (select max(dbt_run_ts) from sat_risk_motor_vehicle);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_risk_motor_vehicle) where dbt_run_ts = (select max(dbt_run_ts) from sat_risk_motor_vehicle) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_risk_motor_vehicle group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 25. sat_aug_agreement    key: AGREEMENT_SYSTEM_HKEY    hub: HUB_AGREEMENT
-- ====================================================================================================
select * from sat_aug_agreement limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct AGREEMENT_SYSTEM_HKEY) as keys_ from sat_aug_agreement group by 1;
-- 2. duplicate key + load time: 0 rows expected
select AGREEMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_agreement group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select AGREEMENT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by AGREEMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_agreement) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_agreement');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_agreement');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_agreement');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct AGREEMENT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_agreement;
-- >>> now run:  dbt run --select sat_aug_agreement
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_agreement where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_agreement);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select AGREEMENT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by AGREEMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_agreement) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_agreement) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select AGREEMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_agreement group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 26. sat_aug_claim_deduction_waiver    key: CLAIM_SYSTEM_HKEY    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_aug_claim_deduction_waiver limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_aug_claim_deduction_waiver group by 1;
-- 2. duplicate key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_deduction_waiver group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_deduction_waiver) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_deduction_waiver');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_deduction_waiver');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_deduction_waiver');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_claim_deduction_waiver;
-- >>> now run:  dbt run --select sat_aug_claim_deduction_waiver
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_claim_deduction_waiver where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_deduction_waiver);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_deduction_waiver) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_deduction_waiver) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_deduction_waiver group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 27. sat_aug_claim_settlement    key: CLAIM_SYSTEM_HKEY    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_aug_claim_settlement limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_aug_claim_settlement group by 1;
-- 2. duplicate key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_settlement group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_settlement) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_settlement');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_settlement');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_settlement');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_claim_settlement;
-- >>> now run:  dbt run --select sat_aug_claim_settlement
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_claim_settlement where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_settlement);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_settlement) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_settlement) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_settlement group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 28. sat_aug_coverage_limits    key: COVERAGE_SYSTEM_HKEY    hub: HUB_COVERAGE
-- ====================================================================================================
select * from sat_aug_coverage_limits limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct COVERAGE_SYSTEM_HKEY) as keys_ from sat_aug_coverage_limits group by 1;
-- 2. duplicate key + load time: 0 rows expected
select COVERAGE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_coverage_limits group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_coverage_limits) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_coverage_limits');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_coverage_limits');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_coverage_limits');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct COVERAGE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_coverage_limits;
-- >>> now run:  dbt run --select sat_aug_coverage_limits
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_coverage_limits where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_coverage_limits);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_coverage_limits) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_coverage_limits) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select COVERAGE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_coverage_limits group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 29. sat_aug_document_dispatch    key: DOCUMENT_SYSTEM_HKEY    hub: HUB_DOCUMENT
-- ====================================================================================================
select * from sat_aug_document_dispatch limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct DOCUMENT_SYSTEM_HKEY) as keys_ from sat_aug_document_dispatch group by 1;
-- 2. duplicate key + load time: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_document_dispatch group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select DOCUMENT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by DOCUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_document_dispatch) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_document_dispatch');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_document_dispatch');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_document_dispatch');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct DOCUMENT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_document_dispatch;
-- >>> now run:  dbt run --select sat_aug_document_dispatch
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_document_dispatch where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_document_dispatch);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select DOCUMENT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by DOCUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_document_dispatch) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_document_dispatch) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_document_dispatch group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 30. sat_aug_kyc_party    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_kyc_party limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_kyc_party group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_kyc_party group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_kyc_party) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_kyc_party');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_kyc_party');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_kyc_party');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_kyc_party;
-- >>> now run:  dbt run --select sat_aug_kyc_party
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_kyc_party where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_kyc_party);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_kyc_party) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_kyc_party) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_kyc_party group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 31. sat_aug_lnk_role_provider    key: PARTY_ROLE_SYSTEM_HKEY    hub: none (orphan check returns SKIPPED)
-- ====================================================================================================
select * from sat_aug_lnk_role_provider limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_ROLE_SYSTEM_HKEY) as keys_ from sat_aug_lnk_role_provider group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_ROLE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_lnk_role_provider group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_ROLE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_ROLE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_lnk_role_provider) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_lnk_role_provider');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_lnk_role_provider');
-- 6. orphan check: PASS (SKIPPED: no hub)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_lnk_role_provider');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_ROLE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_lnk_role_provider;
-- >>> now run:  dbt run --select sat_aug_lnk_role_provider
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_lnk_role_provider where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_lnk_role_provider);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_ROLE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_ROLE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_lnk_role_provider) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_lnk_role_provider) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_ROLE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_lnk_role_provider group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 32. sat_aug_party_agent_production    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_agent_production limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_agent_production group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_agent_production group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_agent_production) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_agent_production');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_agent_production');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_agent_production');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_agent_production;
-- >>> now run:  dbt run --select sat_aug_party_agent_production
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_agent_production where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_agent_production);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_agent_production) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_agent_production) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_agent_production group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 33. sat_aug_party_banking    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_banking limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_banking group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_banking group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_banking) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_banking');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_banking');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_banking');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_banking;
-- >>> now run:  dbt run --select sat_aug_party_banking
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_banking where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_banking);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_banking) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_banking) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_banking group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 34. sat_aug_party_digital_identity    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_digital_identity limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_digital_identity group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_digital_identity group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_digital_identity) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_digital_identity');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_digital_identity');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_digital_identity');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_digital_identity;
-- >>> now run:  dbt run --select sat_aug_party_digital_identity
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_digital_identity where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_digital_identity);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_digital_identity) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_digital_identity) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_digital_identity group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 35. sat_aug_party_record_remarks    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_record_remarks limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_record_remarks group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_record_remarks group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_record_remarks) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_record_remarks');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_record_remarks');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_record_remarks');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_record_remarks;
-- >>> now run:  dbt run --select sat_aug_party_record_remarks
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_record_remarks where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_record_remarks);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_record_remarks) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_record_remarks) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_record_remarks group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 36. sat_aug_party_suspension_negative_action    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_suspension_negative_action limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_suspension_negative_action group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_suspension_negative_action group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_suspension_negative_action) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_suspension_negative_action');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_suspension_negative_action');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_suspension_negative_action');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_suspension_negative_action;
-- >>> now run:  dbt run --select sat_aug_party_suspension_negative_action
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_suspension_negative_action where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_suspension_negative_action);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_suspension_negative_action) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_suspension_negative_action) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_suspension_negative_action group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 37. sat_aug_policy_property_line    key: POLICY_SYSTEM_HKEY    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_aug_policy_property_line limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_policy_property_line group by 1;
-- 2. duplicate key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_property_line group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_property_line) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_property_line');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_property_line');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_property_line');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_policy_property_line;
-- >>> now run:  dbt run --select sat_aug_policy_property_line
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_policy_property_line where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_property_line);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_property_line) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_property_line) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_property_line group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 38. sat_aug_policy_uw_query    key: POLICY_SYSTEM_HKEY    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_aug_policy_uw_query limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_policy_uw_query group by 1;
-- 2. duplicate key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_uw_query group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_uw_query) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_uw_query');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_uw_query');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_uw_query');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_policy_uw_query;
-- >>> now run:  dbt run --select sat_aug_policy_uw_query
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_policy_uw_query where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_uw_query);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_uw_query) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_uw_query) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_uw_query group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 39. sat_aug_quote_coverage_line    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_coverage_line limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_coverage_line group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_coverage_line group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_coverage_line) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_coverage_line');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_coverage_line');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_coverage_line');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_quote_coverage_line;
-- >>> now run:  dbt run --select sat_aug_quote_coverage_line
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_quote_coverage_line where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_coverage_line);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_coverage_line) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_coverage_line) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_coverage_line group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 40. sat_aug_quote_nominee_declaration    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_nominee_declaration limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_nominee_declaration group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_nominee_declaration group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_nominee_declaration) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_nominee_declaration');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_nominee_declaration');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_nominee_declaration');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_quote_nominee_declaration;
-- >>> now run:  dbt run --select sat_aug_quote_nominee_declaration
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_quote_nominee_declaration where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_nominee_declaration);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_nominee_declaration) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_nominee_declaration) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_nominee_declaration group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 41. sat_aug_quote_uw_query    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_uw_query limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_uw_query group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_uw_query group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_uw_query) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_uw_query');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_uw_query');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_uw_query');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_quote_uw_query;
-- >>> now run:  dbt run --select sat_aug_quote_uw_query
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_quote_uw_query where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_uw_query);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_uw_query) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_uw_query) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_uw_query group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 42. sat_aug_risk_travel_trip_itinerary    key: RISK_OBJECT_SYSTEM_HKEY    hub: HUB_RISK_OBJECT
-- ====================================================================================================
select * from sat_aug_risk_travel_trip_itinerary limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_aug_risk_travel_trip_itinerary group by 1;
-- 2. duplicate key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_risk_travel_trip_itinerary group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_risk_travel_trip_itinerary) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_risk_travel_trip_itinerary');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_risk_travel_trip_itinerary');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_risk_travel_trip_itinerary');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_risk_travel_trip_itinerary;
-- >>> now run:  dbt run --select sat_aug_risk_travel_trip_itinerary
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_risk_travel_trip_itinerary where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_risk_travel_trip_itinerary);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_risk_travel_trip_itinerary) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_risk_travel_trip_itinerary) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_risk_travel_trip_itinerary group by 1, 2 having count(*) > 1;
