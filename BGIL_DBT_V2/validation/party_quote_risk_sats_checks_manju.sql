-- Validation script (manju): 10 sats = 8 single (automate_dv.sat) first, then 2 multi-active (automate_dv.ma_sat).
-- PART 1: SINGLE SATS
-- Validation script: 8 single (standard automate_dv.sat) sats (party, quote and risk object sats).
-- Run each block top to bottom in the Snowflake worksheet. Expected result is in each comment.
-- Duplicate check = same key + same LOAD_DATETIME (a key with history has many rows; that is correct).
-- Incremental: step 7 before the dbt rerun, step 8 after it.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;

-- ====================================================================================================
-- 01. sat_party_legal_panel    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_legal_panel limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_legal_panel group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_legal_panel group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_legal_panel) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_legal_panel');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_legal_panel');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_legal_panel');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_legal_panel;
-- >>> now run:  dbt run --select sat_party_legal_panel
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_legal_panel where dbt_run_ts = (select max(dbt_run_ts) from sat_party_legal_panel);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_legal_panel) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_legal_panel) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_legal_panel group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 02. sat_party_onboarding_journey    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_party_onboarding_journey limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_onboarding_journey group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_onboarding_journey group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_onboarding_journey) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_onboarding_journey');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_onboarding_journey');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_onboarding_journey');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_onboarding_journey;
-- >>> now run:  dbt run --select sat_party_onboarding_journey
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_onboarding_journey where dbt_run_ts = (select max(dbt_run_ts) from sat_party_onboarding_journey);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_onboarding_journey) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_onboarding_journey) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_onboarding_journey group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 03. sat_aug_party_claim_history    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_claim_history limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_claim_history group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_claim_history group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_claim_history) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_claim_history');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_claim_history');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_claim_history');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_claim_history;
-- >>> now run:  dbt run --select sat_aug_party_claim_history
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_claim_history where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_claim_history);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_claim_history) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_claim_history) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_claim_history group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 04. sat_aug_party_interaction    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_interaction limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_interaction group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_interaction group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_interaction) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_interaction');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_interaction');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_interaction');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_interaction;
-- >>> now run:  dbt run --select sat_aug_party_interaction
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_interaction where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_interaction);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_interaction) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_interaction) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_interaction group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 05. sat_aug_party_preference_profile    key: PARTY_SYSTEM_HKEY    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_preference_profile limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_preference_profile group by 1;
-- 2. duplicate key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_preference_profile group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_preference_profile) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_preference_profile');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_preference_profile');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_preference_profile');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_party_preference_profile;
-- >>> now run:  dbt run --select sat_aug_party_preference_profile
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_party_preference_profile where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_preference_profile);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_preference_profile) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_preference_profile) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_preference_profile group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 06. sat_aug_quote_insured_declaration    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_insured_declaration limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_insured_declaration group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_insured_declaration group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_insured_declaration) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_insured_declaration');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_insured_declaration');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_insured_declaration');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_quote_insured_declaration;
-- >>> now run:  dbt run --select sat_aug_quote_insured_declaration
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_quote_insured_declaration where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_insured_declaration);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_insured_declaration) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_insured_declaration) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_insured_declaration group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 07. sat_aug_quote_travel_trip_schedule    key: QUOTE_SYSTEM_HKEY    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_travel_trip_schedule limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_travel_trip_schedule group by 1;
-- 2. duplicate key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_travel_trip_schedule group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_travel_trip_schedule) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_travel_trip_schedule');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_travel_trip_schedule');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_travel_trip_schedule');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_quote_travel_trip_schedule;
-- >>> now run:  dbt run --select sat_aug_quote_travel_trip_schedule
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_quote_travel_trip_schedule where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_travel_trip_schedule);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_travel_trip_schedule) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_travel_trip_schedule) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_travel_trip_schedule group by 1, 2 having count(*) > 1;

-- ====================================================================================================
-- 08. sat_aug_risk_travel_sponsor    key: RISK_OBJECT_SYSTEM_HKEY    hub: HUB_RISK_OBJECT
-- ====================================================================================================
select * from sat_aug_risk_travel_sponsor limit 100;
-- 1. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_aug_risk_travel_sponsor group by 1;
-- 2. duplicate key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_risk_travel_sponsor group by 1, 2 having count(*) > 1;
-- 3. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_risk_travel_sponsor) where hashdiff = prev_hashdiff;
-- 4. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_risk_travel_sponsor');
-- 5. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_risk_travel_sponsor');
-- 6. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_risk_travel_sponsor');
-- 7. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_risk_travel_sponsor;
-- >>> now run:  dbt run --select sat_aug_risk_travel_sponsor
-- 8. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_risk_travel_sponsor where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_risk_travel_sponsor);
--    rows re-inserted although nothing changed: 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_risk_travel_sponsor) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_risk_travel_sponsor) and hashdiff = prev_hashdiff;
--    duplicates after rerun: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_risk_travel_sponsor group by 1, 2 having count(*) > 1;

-- ####################################################################################################
-- PART 2: MULTI-ACTIVE SATS
-- ####################################################################################################
-- Validation script: 2 multi-active (automate_dv.ma_sat) sats (party identification, quote cover detail).
-- A multi-active sat holds a SET of rows per key per load (one per multi-active key / CDK).
--   duplicate      = same key + CDK + LOAD_DATETIME
--   HASHDIFF       = one per ROW (the multi-active key is part of it). automate_dv.ma_sat inserts a new set when the
--                    row count or any row HASHDIFF of the key differs from the active set.
--   set fingerprint = HASH_AGG(HASHDIFF) per key + load: a load whose fingerprint equals the previous load is a re-insert
-- Run each block top to bottom. Expected result is in each comment. Step 8 before the dbt rerun, step 9 after it.
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;

-- ====================================================================================================
-- 01. sat_aug_party_identification    key: PARTY_SYSTEM_HKEY    multi-active key: IDENTIFICATION_TYPE_CODE_CK    hub: HUB_PARTY
-- ====================================================================================================
select * from sat_aug_party_identification limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_party_identification group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, IDENTIFICATION_TYPE_CODE_CK, load_datetime, count(*) from sat_aug_party_identification group by 1, 2, 3 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, IDENTIFICATION_TYPE_CODE_CK from sat_aug_party_identification where IDENTIFICATION_TYPE_CODE_CK is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_party_identification group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_party_identification group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_identification');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_identification');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_identification');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_party_identification;
-- >>> now run:  dbt run --select sat_aug_party_identification
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct PARTY_SYSTEM_HKEY) as new_keys from sat_aug_party_identification where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_identification);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_party_identification group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_party_identification);
--    duplicates after rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, IDENTIFICATION_TYPE_CODE_CK, load_datetime, count(*) from sat_aug_party_identification group by 1, 2, 3 having count(*) > 1;

-- ====================================================================================================
-- 02. sat_aug_quote_cover_detail    key: QUOTE_SYSTEM_HKEY    multi-active key: COVERAGE_REFERENCE, COVERAGE_SEQUENCE    hub: HUB_QUOTE
-- ====================================================================================================
select * from sat_aug_quote_cover_detail limit 100;
-- 1. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct QUOTE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_quote_cover_detail group by 1;
-- 2. duplicate key + multi-active key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, COVERAGE_REFERENCE, COVERAGE_SEQUENCE, load_datetime, count(*) from sat_aug_quote_cover_detail group by 1, 2, 3, 4 having count(*) > 1;
-- 3. multi-active key NULL: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, COVERAGE_REFERENCE, COVERAGE_SEQUENCE from sat_aug_quote_cover_detail where COVERAGE_REFERENCE is null or COVERAGE_SEQUENCE is null limit 100;
-- 4. same row (same HASHDIFF) twice in one set: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_quote_cover_detail group by 1, 2, 3 having count(*) > 1;
-- 5. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select QUOTE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_quote_cover_detail group by 1, 2)) where set_fp = prev_set_fp;
-- 6. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_cover_detail');
-- 7a. pk check: PASS (if it groups by key only, it flags normal multi-active rows: use step 2 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_cover_detail');
-- 7b. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_cover_detail');
-- 8. incremental, BEFORE rerun: note the numbers
select count(*) as rows_before, count(distinct QUOTE_SYSTEM_HKEY) as keys_before, count(distinct QUOTE_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_aug_quote_cover_detail;
-- >>> now run:  dbt run --select sat_aug_quote_cover_detail
-- 9. incremental, AFTER rerun: new_rows = 0 if the source did not change
select count(*) as new_rows, count(distinct QUOTE_SYSTEM_HKEY) as new_keys from sat_aug_quote_cover_detail where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_cover_detail);
--    sets re-inserted although nothing changed: 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_aug_quote_cover_detail group by 1, 2) q
  qualify lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_aug_quote_cover_detail);
--    duplicates after rerun: 0 rows expected
select QUOTE_SYSTEM_HKEY, COVERAGE_REFERENCE, COVERAGE_SEQUENCE, load_datetime, count(*) from sat_aug_quote_cover_detail group by 1, 2, 3, 4 having count(*) > 1;
