-- Validation script: 14 multi-active (automate_dv.ma_sat) sats from the review list.
-- A multi-active sat holds a SET of rows per key per load (one per multi-active key / CDK).
--   duplicate      = same key + CDK + LOAD_DATETIME
--   HASHDIFF       = one per ROW (the multi-active key is part of it). automate_dv.ma_sat inserts a new set when the
--                    row count or any row HASHDIFF of the key differs from the active set.
--   set fingerprint = HASH_AGG(HASHDIFF) per key + load: a load whose fingerprint equals the previous load is a re-insert
-- Run each block top to bottom. Expected result is in each comment. Step 8 before the dbt rerun, step 9 after it.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;

-- ====================================================================================================
-- 01. sat_claim_provider_billing    key: CLAIM_SYSTEM_HKEY    multi-active key: BILL_NUMBER    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_claim_provider_billing limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct CLAIM_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_claim_provider_billing group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, BILL_NUMBER, load_datetime, count(*) from sat_claim_provider_billing group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, BILL_NUMBER from sat_claim_provider_billing where BILL_NUMBER is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_claim_provider_billing group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select CLAIM_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_claim_provider_billing group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_provider_billing');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_provider_billing');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_provider_billing');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, count(distinct CLAIM_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_claim_provider_billing;
-- >>> now run:  dbt run --select sat_claim_provider_billing
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct CLAIM_SYSTEM_HKEY) as new_keys from sat_claim_provider_billing where dbt_run_ts = (select max(dbt_run_ts) from sat_claim_provider_billing);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_claim_provider_billing group by 1, 2) q
  qualify lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_claim_provider_billing);
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, BILL_NUMBER, load_datetime, count(*) from sat_claim_provider_billing group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 02. sat_coverage_sublimit_schedule    key: COVERAGE_SYSTEM_HKEY    multi-active key: ACTIVE_SEQUENCE_NUMBER    hub: HUB_COVERAGE
-- ====================================================================================================
select * from sat_coverage_sublimit_schedule limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct COVERAGE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct COVERAGE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_coverage_sublimit_schedule group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select COVERAGE_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_coverage_sublimit_schedule group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select COVERAGE_SYSTEM_HKEY, load_datetime, ACTIVE_SEQUENCE_NUMBER from sat_coverage_sublimit_schedule where ACTIVE_SEQUENCE_NUMBER is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select COVERAGE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_coverage_sublimit_schedule group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select COVERAGE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_coverage_sublimit_schedule group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_coverage_sublimit_schedule');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_coverage_sublimit_schedule');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_coverage_sublimit_schedule');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct COVERAGE_SYSTEM_HKEY) as keys_before, count(distinct COVERAGE_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_coverage_sublimit_schedule;
-- >>> now run:  dbt run --select sat_coverage_sublimit_schedule
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct COVERAGE_SYSTEM_HKEY) as new_keys from sat_coverage_sublimit_schedule where dbt_run_ts = (select max(dbt_run_ts) from sat_coverage_sublimit_schedule);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_coverage_sublimit_schedule group by 1, 2) q
  qualify lag(set_fp) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_coverage_sublimit_schedule);
--    duplicates after rerun: 0 rows expected
select COVERAGE_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_coverage_sublimit_schedule group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 03. sat_party_digital_identity    key: PARTY_SYSTEM_HKEY    multi-active key: ACTIVE_SEQUENCE_NUMBER    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_digital_identity limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_party_digital_identity group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_party_digital_identity group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, ACTIVE_SEQUENCE_NUMBER from sat_party_digital_identity where ACTIVE_SEQUENCE_NUMBER is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_party_digital_identity group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_party_digital_identity group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_digital_identity');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_digital_identity');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_digital_identity');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_party_digital_identity;
-- >>> now run:  dbt run --select sat_party_digital_identity
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct PARTY_SYSTEM_HKEY) as new_keys from sat_party_digital_identity where dbt_run_ts = (select max(dbt_run_ts) from sat_party_digital_identity);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_party_digital_identity group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_party_digital_identity);
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_party_digital_identity group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 04. sat_party_kyc_reference    key: PARTY_SYSTEM_HKEY    multi-active key: KYC_REFERENCE_TYPE    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_kyc_reference limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_party_kyc_reference group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, KYC_REFERENCE_TYPE, load_datetime, count(*) from sat_party_kyc_reference group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, KYC_REFERENCE_TYPE from sat_party_kyc_reference where KYC_REFERENCE_TYPE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_party_kyc_reference group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_party_kyc_reference group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_kyc_reference');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_kyc_reference');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_kyc_reference');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_party_kyc_reference;
-- >>> now run:  dbt run --select sat_party_kyc_reference
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct PARTY_SYSTEM_HKEY) as new_keys from sat_party_kyc_reference where dbt_run_ts = (select max(dbt_run_ts) from sat_party_kyc_reference);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_party_kyc_reference group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_party_kyc_reference);
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, KYC_REFERENCE_TYPE, load_datetime, count(*) from sat_party_kyc_reference group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 05. sat_party_org_directors    key: PARTY_SYSTEM_HKEY    multi-active key: PERSONROLE    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_org_directors limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_party_org_directors group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, PERSONROLE, load_datetime, count(*) from sat_party_org_directors group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, PERSONROLE from sat_party_org_directors where PERSONROLE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_party_org_directors group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_party_org_directors group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_org_directors');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_org_directors');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_org_directors');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_party_org_directors;
-- >>> now run:  dbt run --select sat_party_org_directors
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct PARTY_SYSTEM_HKEY) as new_keys from sat_party_org_directors where dbt_run_ts = (select max(dbt_run_ts) from sat_party_org_directors);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_party_org_directors group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_party_org_directors);
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, PERSONROLE, load_datetime, count(*) from sat_party_org_directors group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 06. sat_policy_classification    key: POLICY_SYSTEM_HKEY    multi-active key: CLASSIFICATION_TYPE    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_policy_classification limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_policy_classification group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, CLASSIFICATION_TYPE, load_datetime, count(*) from sat_policy_classification group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, CLASSIFICATION_TYPE from sat_policy_classification where CLASSIFICATION_TYPE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_policy_classification group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_policy_classification group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_classification');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_classification');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_classification');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_policy_classification;
-- >>> now run:  dbt run --select sat_policy_classification
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct POLICY_SYSTEM_HKEY) as new_keys from sat_policy_classification where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_classification);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_policy_classification group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_policy_classification);
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, CLASSIFICATION_TYPE, load_datetime, count(*) from sat_policy_classification group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 07. sat_policy_sum_insured_breakup    key: POLICY_SYSTEM_HKEY    multi-active key: SUM_INSURED_HEAD    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_policy_sum_insured_breakup limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_policy_sum_insured_breakup group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, SUM_INSURED_HEAD, load_datetime, count(*) from sat_policy_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, SUM_INSURED_HEAD from sat_policy_sum_insured_breakup where SUM_INSURED_HEAD is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_policy_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_policy_sum_insured_breakup group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_sum_insured_breakup');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_sum_insured_breakup');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_sum_insured_breakup');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_policy_sum_insured_breakup;
-- >>> now run:  dbt run --select sat_policy_sum_insured_breakup
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct POLICY_SYSTEM_HKEY) as new_keys from sat_policy_sum_insured_breakup where dbt_run_ts = (select max(dbt_run_ts) from sat_policy_sum_insured_breakup);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_policy_sum_insured_breakup group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_policy_sum_insured_breakup);
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, SUM_INSURED_HEAD, load_datetime, count(*) from sat_policy_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 08. sat_risk_person_member    key: RISK_OBJECT_SYSTEM_HKEY    multi-active key: MEMBER_SEQUENCE    hub: HUB_RISK_OBJECT
-- ====================================================================================================
select * from sat_risk_person_member limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct RISK_OBJECT_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_risk_person_member group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, MEMBER_SEQUENCE, load_datetime, count(*) from sat_risk_person_member group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, MEMBER_SEQUENCE from sat_risk_person_member where MEMBER_SEQUENCE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_risk_person_member group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_risk_person_member group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_risk_person_member');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_risk_person_member');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_risk_person_member');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_before, count(distinct RISK_OBJECT_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_risk_person_member;
-- >>> now run:  dbt run --select sat_risk_person_member
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct RISK_OBJECT_SYSTEM_HKEY) as new_keys from sat_risk_person_member where dbt_run_ts = (select max(dbt_run_ts) from sat_risk_person_member);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_risk_person_member group by 1, 2) q
  qualify lag(set_fp) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_risk_person_member);
--    duplicates after rerun: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, MEMBER_SEQUENCE, load_datetime, count(*) from sat_risk_person_member group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 09. sat_aug_claim_exclusion_applied    key: CLAIM_SYSTEM_HKEY    multi-active key: EXCLUSION_SET_CODE    hub: HUB_CLAIM
-- ====================================================================================================
select * from sat_aug_claim_exclusion_applied limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct CLAIM_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_claim_exclusion_applied group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, EXCLUSION_SET_CODE, load_datetime, count(*) from sat_aug_claim_exclusion_applied group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, EXCLUSION_SET_CODE from sat_aug_claim_exclusion_applied where EXCLUSION_SET_CODE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_claim_exclusion_applied group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select CLAIM_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_claim_exclusion_applied group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_exclusion_applied');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_exclusion_applied');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_exclusion_applied');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct CLAIM_SYSTEM_HKEY) as keys_before, count(distinct CLAIM_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_claim_exclusion_applied;
-- >>> now run:  dbt run --select sat_aug_claim_exclusion_applied
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct CLAIM_SYSTEM_HKEY) as new_keys from sat_aug_claim_exclusion_applied where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_exclusion_applied);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_claim_exclusion_applied group by 1, 2) q
  qualify lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_claim_exclusion_applied);
--    duplicates after rerun: 0 rows expected
select CLAIM_SYSTEM_HKEY, EXCLUSION_SET_CODE, load_datetime, count(*) from sat_aug_claim_exclusion_applied group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 10. sat_aug_party_legal_panel_role_line    key: PARTY_SYSTEM_HKEY    multi-active key: PANELROLECODE    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_legal_panel_role_line limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_party_legal_panel_role_line group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, PANELROLECODE, load_datetime, count(*) from sat_aug_party_legal_panel_role_line group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, PANELROLECODE from sat_aug_party_legal_panel_role_line where PANELROLECODE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_party_legal_panel_role_line group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_party_legal_panel_role_line group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_legal_panel_role_line');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_legal_panel_role_line');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_legal_panel_role_line');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_party_legal_panel_role_line;
-- >>> now run:  dbt run --select sat_aug_party_legal_panel_role_line
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct PARTY_SYSTEM_HKEY) as new_keys from sat_aug_party_legal_panel_role_line where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_legal_panel_role_line);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_party_legal_panel_role_line group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_legal_panel_role_line);
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, PANELROLECODE, load_datetime, count(*) from sat_aug_party_legal_panel_role_line group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 11. sat_aug_policy_coverage_schedule    key: POLICY_SYSTEM_HKEY    multi-active key: COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_aug_policy_coverage_schedule limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_policy_coverage_schedule group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK, load_datetime, count(*) from sat_aug_policy_coverage_schedule group by 1, 2, 3, 4 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK from sat_aug_policy_coverage_schedule where COVERAGE_REFERENCE_CK is null or COVERAGE_SEQUENCE_CK is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_policy_coverage_schedule group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_policy_coverage_schedule group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_coverage_schedule');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_coverage_schedule');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_coverage_schedule');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_policy_coverage_schedule;
-- >>> now run:  dbt run --select sat_aug_policy_coverage_schedule
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct POLICY_SYSTEM_HKEY) as new_keys from sat_aug_policy_coverage_schedule where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_coverage_schedule);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_policy_coverage_schedule group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_coverage_schedule);
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, COVERAGE_REFERENCE_CK, COVERAGE_SEQUENCE_CK, load_datetime, count(*) from sat_aug_policy_coverage_schedule group by 1, 2, 3, 4 having count(*) > 1;

-- ====================================================================================================
-- 12. sat_aug_policy_document_dispatch    key: POLICY_SYSTEM_HKEY    multi-active key: DISPATCH_SERIAL_NUMBER    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_aug_policy_document_dispatch limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_policy_document_dispatch group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, DISPATCH_SERIAL_NUMBER, load_datetime, count(*) from sat_aug_policy_document_dispatch group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, DISPATCH_SERIAL_NUMBER from sat_aug_policy_document_dispatch where DISPATCH_SERIAL_NUMBER is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_policy_document_dispatch group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_policy_document_dispatch group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_document_dispatch');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_document_dispatch');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_document_dispatch');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_policy_document_dispatch;
-- >>> now run:  dbt run --select sat_aug_policy_document_dispatch
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct POLICY_SYSTEM_HKEY) as new_keys from sat_aug_policy_document_dispatch where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_document_dispatch);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_policy_document_dispatch group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_document_dispatch);
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, DISPATCH_SERIAL_NUMBER, load_datetime, count(*) from sat_aug_policy_document_dispatch group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 13. sat_aug_policy_intermediary_split    key: POLICY_SYSTEM_HKEY    multi-active key: INTERMEDIARY_REFERENCE_CK    hub: HUB_POLICY
-- ====================================================================================================
select * from sat_aug_policy_intermediary_split limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_policy_intermediary_split group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, INTERMEDIARY_REFERENCE_CK, load_datetime, count(*) from sat_aug_policy_intermediary_split group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, INTERMEDIARY_REFERENCE_CK from sat_aug_policy_intermediary_split where INTERMEDIARY_REFERENCE_CK is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_policy_intermediary_split group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_policy_intermediary_split group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_intermediary_split');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_intermediary_split');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_intermediary_split');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_policy_intermediary_split;
-- >>> now run:  dbt run --select sat_aug_policy_intermediary_split
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct POLICY_SYSTEM_HKEY) as new_keys from sat_aug_policy_intermediary_split where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_intermediary_split);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_policy_intermediary_split group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_policy_intermediary_split);
--    duplicates after rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, INTERMEDIARY_REFERENCE_CK, load_datetime, count(*) from sat_aug_policy_intermediary_split group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 14. sat_aug_quote_sum_insured_breakup    key: QUOTE_SYSTEM_HKEY    multi-active key: SUM_INSURED_HEAD    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_sum_insured_breakup limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct QUOTE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_quote_sum_insured_breakup group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, SUM_INSURED_HEAD, load_datetime, count(*) from sat_aug_quote_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, SUM_INSURED_HEAD from sat_aug_quote_sum_insured_breakup where SUM_INSURED_HEAD is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_quote_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select QUOTE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_quote_sum_insured_breakup group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_sum_insured_breakup');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_sum_insured_breakup');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_sum_insured_breakup');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, count(distinct QUOTE_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_quote_sum_insured_breakup;
-- >>> now run:  dbt run --select sat_aug_quote_sum_insured_breakup
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct QUOTE_SYSTEM_HKEY) as new_keys from sat_aug_quote_sum_insured_breakup where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_sum_insured_breakup);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_quote_sum_insured_breakup group by 1, 2) q
  qualify lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_sum_insured_breakup);
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, SUM_INSURED_HEAD, load_datetime, count(*) from sat_aug_quote_sum_insured_breakup group by 1, 2, 3 having count(*) > 1;
