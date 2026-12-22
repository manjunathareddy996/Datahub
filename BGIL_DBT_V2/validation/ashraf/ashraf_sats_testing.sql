-- =================================================================================================
-- ASHRAF - SATELLITE TESTING SHEET (BGIL_DBT_V2, schema TRANSACTIONAL)
-- =================================================================================================
-- 55 satellites assigned to Ashraf in BGIL_DBT_V2_Model_Review_Tracker.xlsx (Review status: TO DO).
-- How to use: run each sat section top to bottom, fill the RESULT SUMMARY of that section, copy it to the tracker.
-- Sections per sat:  A data preview + systems | B duplicate / hashdiff checks | C procedure checks | D incremental (Opus sats only).
-- Duplicate check = same key + same LOAD_DATETIME. Multi-active sats also include the multi-active key.
-- Incremental (D): run D1, then the dbt command in the comment, then D2 to D4. Only sats that load Opus have D.
-- Fill PASS / FAIL (+ short reason) after each check.
--
USE DATABASE BAGIC_PREPROD_CURATED_DB;
USE SCHEMA TRANSACTIONAL;


-- #################################################################################################
-- ## 01. sat_claim_assessment_summary
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_claim_assessment_summary
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_claim_assessment_summary limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_assessment_summary group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_assessment_summary group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_assessment_summary) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_assessment_summary');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_assessment_summary');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_assessment_summary');

-- #################################################################################################
-- ## 02. sat_claim_header
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_claim_header
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_claim_header limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_header group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_header group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_header) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_header');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_header');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_header');

-- #################################################################################################
-- ## 03. sat_claim_recovery_salvage
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_claim_recovery_salvage
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_claim_recovery_salvage limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_recovery_salvage group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_recovery_salvage group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_recovery_salvage) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_recovery_salvage');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_recovery_salvage');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_recovery_salvage');

-- #################################################################################################
-- ## 04. sat_claim_reserve
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY     Multi-active key: RESERVE_HEAD
--   Hub        : HUB_CLAIM
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_claim_reserve
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_claim_reserve limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct CLAIM_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_claim_reserve group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, RESERVE_HEAD, load_datetime, count(*) from sat_claim_reserve group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, RESERVE_HEAD from sat_claim_reserve where RESERVE_HEAD is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_claim_reserve group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select CLAIM_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_claim_reserve group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_reserve');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_reserve');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_reserve');

-- #################################################################################################
-- ## 05. sat_claim_tp_forensic
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_claim_tp_forensic
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_claim_tp_forensic limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_claim_tp_forensic group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_claim_tp_forensic group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_claim_tp_forensic) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_claim_tp_forensic');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_claim_tp_forensic');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_tp_forensic');

-- #################################################################################################
-- ## 06. sat_common_contact
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard + VARIANT  (VARIANT columns: check them in the data preview)
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Partner, Opus Travel, Maximus Partner, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_common_contact
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_common_contact limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_common_contact group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_common_contact group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_contact) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_contact');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_contact');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_contact');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_common_contact;
-- >>> now run:  dbt run --select sat_common_contact
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_common_contact where dbt_run_ts = (select max(dbt_run_ts) from sat_common_contact);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_contact) where dbt_run_ts = (select max(dbt_run_ts) from sat_common_contact) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_common_contact group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 07. sat_common_monetary_context
-- #################################################################################################
--   Key        : FINANCIAL_TRANSACTION_SYSTEM_HKEY
--   Hub        : HUB_FINANCIAL_TRANSACTION
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_common_monetary_context
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_common_monetary_context limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_ from sat_common_monetary_context group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, count(*) from sat_common_monetary_context group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_common_monetary_context) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_common_monetary_context');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_common_monetary_context');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_common_monetary_context');

-- #################################################################################################
-- ## 08. sat_document_definition
-- #################################################################################################
--   Key        : DOCUMENT_SYSTEM_HKEY
--   Hub        : HUB_DOCUMENT
--   Type       : Standard
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Partner, Maximus Partner, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_document_definition
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_document_definition limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct DOCUMENT_SYSTEM_HKEY) as keys_ from sat_document_definition group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select DOCUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_document_definition group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select DOCUMENT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by DOCUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_document_definition) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_document_definition');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_document_definition');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_document_definition');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct DOCUMENT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_document_definition;
-- >>> now run:  dbt run --select sat_document_definition
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_document_definition where dbt_run_ts = (select max(dbt_run_ts) from sat_document_definition);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select DOCUMENT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by DOCUMENT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_document_definition) where dbt_run_ts = (select max(dbt_run_ts) from sat_document_definition) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, load_datetime, count(*) from sat_document_definition group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 09. sat_fintxn_accounting
-- #################################################################################################
--   Key        : FINANCIAL_TRANSACTION_SYSTEM_HKEY
--   Hub        : HUB_FINANCIAL_TRANSACTION
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_fintxn_accounting
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_fintxn_accounting limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_ from sat_fintxn_accounting group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, count(*) from sat_fintxn_accounting group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_fintxn_accounting) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_fintxn_accounting');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_fintxn_accounting');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_fintxn_accounting');

-- #################################################################################################
-- ## 10. sat_fintxn_commission
-- #################################################################################################
--   Key        : FINANCIAL_TRANSACTION_SYSTEM_HKEY     Multi-active key: COMMISSION_TYPE_CK
--   Hub        : HUB_FINANCIAL_TRANSACTION
--   Type       : Multi-active
--   Systems    : OPUS      LOBs: Opus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_fintxn_commission
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_fintxn_commission limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_fintxn_commission group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, COMMISSION_TYPE_CK, load_datetime, count(*) from sat_fintxn_commission group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, COMMISSION_TYPE_CK from sat_fintxn_commission where COMMISSION_TYPE_CK is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_fintxn_commission group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_fintxn_commission group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_fintxn_commission');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_fintxn_commission');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_fintxn_commission');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY) as keys_before, count(distinct FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_fintxn_commission;
-- >>> now run:  dbt run --select sat_fintxn_commission
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_fintxn_commission where dbt_run_ts = (select max(dbt_run_ts) from sat_fintxn_commission);
-- D3. sets re-inserted although nothing changed: 0 rows expected
select * from (select FINANCIAL_TRANSACTION_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_fintxn_commission group by 1, 2) q
  qualify lag(set_fp) over (partition by FINANCIAL_TRANSACTION_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_fintxn_commission);
-- D4. duplicates after the rerun: 0 rows expected
select FINANCIAL_TRANSACTION_SYSTEM_HKEY, COMMISSION_TYPE_CK, load_datetime, count(*) from sat_fintxn_commission group by 1, 2, 3 having count(*) > 1;

-- #################################################################################################
-- ## 11. sat_lnk_party_role_core
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY     Multi-active key: ROLE_CODE, ROLE_SEQUENCE
--   Hub        : HUB_PARTY
--   Type       : Multi-active
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Partner, Maximus Partner, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_lnk_party_role_core
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_lnk_party_role_core limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_lnk_party_role_core group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, ROLE_CODE, ROLE_SEQUENCE, load_datetime, count(*) from sat_lnk_party_role_core group by 1, 2, 3, 4 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, ROLE_CODE, ROLE_SEQUENCE from sat_lnk_party_role_core where ROLE_CODE is null or ROLE_SEQUENCE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_lnk_party_role_core group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_lnk_party_role_core group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_lnk_party_role_core');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_lnk_party_role_core');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_party_role_core');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, count(distinct PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_lnk_party_role_core;
-- >>> now run:  dbt run --select sat_lnk_party_role_core
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_lnk_party_role_core where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_party_role_core);
-- D3. sets re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_lnk_party_role_core group by 1, 2) q
  qualify lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_party_role_core);
-- D4. duplicates after the rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, ROLE_CODE, ROLE_SEQUENCE, load_datetime, count(*) from sat_lnk_party_role_core group by 1, 2, 3, 4 having count(*) > 1;

-- #################################################################################################
-- ## 12. sat_lnk_policy_party_role
-- #################################################################################################
--   Key        : POLICY_PARTY_SYSTEM_HKEY     Multi-active key: ROLE_SEQUENCE, PARTY_ROLE_TYPE
--   Hub        : none (orphan check returns SKIPPED)
--   Type       : Multi-active
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Partner, Opus Travel, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_lnk_policy_party_role
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_lnk_policy_party_role limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_lnk_policy_party_role group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_PARTY_SYSTEM_HKEY, ROLE_SEQUENCE, PARTY_ROLE_TYPE, load_datetime, count(*) from sat_lnk_policy_party_role group by 1, 2, 3, 4 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select POLICY_PARTY_SYSTEM_HKEY, load_datetime, ROLE_SEQUENCE, PARTY_ROLE_TYPE from sat_lnk_policy_party_role where ROLE_SEQUENCE is null or PARTY_ROLE_TYPE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_lnk_policy_party_role group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_lnk_policy_party_role group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_lnk_policy_party_role');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_lnk_policy_party_role');
-- C3. orphan check: PASS (SKIPPED expected: no hub)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_policy_party_role');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_PARTY_SYSTEM_HKEY) as keys_before, count(distinct POLICY_PARTY_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_lnk_policy_party_role;
-- >>> now run:  dbt run --select sat_lnk_policy_party_role
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_lnk_policy_party_role where dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_policy_party_role);
-- D3. sets re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_PARTY_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_lnk_policy_party_role group by 1, 2) q
  qualify lag(set_fp) over (partition by POLICY_PARTY_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_lnk_policy_party_role);
-- D4. duplicates after the rerun: 0 rows expected
select POLICY_PARTY_SYSTEM_HKEY, ROLE_SEQUENCE, PARTY_ROLE_TYPE, load_datetime, count(*) from sat_lnk_policy_party_role group by 1, 2, 3, 4 having count(*) > 1;

-- #################################################################################################
-- ## 13. sat_lnk_role_employee
-- #################################################################################################
--   Key        : PARTY_ROLE_SYSTEM_HKEY
--   Hub        : none (orphan check returns SKIPPED)
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner, Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_lnk_role_employee
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_lnk_role_employee limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_ROLE_SYSTEM_HKEY) as keys_ from sat_lnk_role_employee group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_ROLE_SYSTEM_HKEY, load_datetime, count(*) from sat_lnk_role_employee group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_ROLE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_ROLE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_lnk_role_employee) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_lnk_role_employee');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_lnk_role_employee');
-- C3. orphan check: PASS (SKIPPED expected: no hub)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_employee');

-- #################################################################################################
-- ## 14. sat_location_profile
-- #################################################################################################
--   Key        : LOCATION_SYSTEM_HKEY
--   Hub        : HUB_LOCATION
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_location_profile
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_location_profile limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct LOCATION_SYSTEM_HKEY) as keys_ from sat_location_profile group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_location_profile group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_location_profile) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_location_profile');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_location_profile');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_location_profile');

-- #################################################################################################
-- ## 15. sat_org_unit_definition
-- #################################################################################################
--   Key        : ORG_UNIT_SYSTEM_HKEY
--   Hub        : HUB_ORG_UNIT
--   Type       : Standard
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Travel, Maximus Partner, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_org_unit_definition
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_org_unit_definition limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct ORG_UNIT_SYSTEM_HKEY) as keys_ from sat_org_unit_definition group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select ORG_UNIT_SYSTEM_HKEY, load_datetime, count(*) from sat_org_unit_definition group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select ORG_UNIT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by ORG_UNIT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_org_unit_definition) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_org_unit_definition');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_org_unit_definition');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_org_unit_definition');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct ORG_UNIT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_org_unit_definition;
-- >>> now run:  dbt run --select sat_org_unit_definition
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_org_unit_definition where dbt_run_ts = (select max(dbt_run_ts) from sat_org_unit_definition);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select ORG_UNIT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by ORG_UNIT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_org_unit_definition) where dbt_run_ts = (select max(dbt_run_ts) from sat_org_unit_definition) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select ORG_UNIT_SYSTEM_HKEY, load_datetime, count(*) from sat_org_unit_definition group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 16. sat_party_agent_licence_line
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_party_agent_licence_line
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_party_agent_licence_line limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_agent_licence_line group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_agent_licence_line group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_agent_licence_line) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_agent_licence_line');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_agent_licence_line');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_agent_licence_line');

-- #################################################################################################
-- ## 17. sat_party_financial_profile
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner, Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_party_financial_profile
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_party_financial_profile limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_financial_profile group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_financial_profile group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_financial_profile) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_financial_profile');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_financial_profile');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_financial_profile');

-- #################################################################################################
-- ## 18. sat_party_group_household
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : OPUS      LOBs: Opus Partner
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_party_group_household
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_party_group_household limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_group_household group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_group_household group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_group_household) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_group_household');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_group_household');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_group_household');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_group_household;
-- >>> now run:  dbt run --select sat_party_group_household
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_group_household where dbt_run_ts = (select max(dbt_run_ts) from sat_party_group_household);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_group_household) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_group_household) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_group_household group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 19. sat_party_identification
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard + VARIANT  (VARIANT columns: check them in the data preview)
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Partner, Opus Travel, Maximus Partner, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_party_identification
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_party_identification limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_party_identification group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_identification group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_identification) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_identification');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_identification');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_identification');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_party_identification;
-- >>> now run:  dbt run --select sat_party_identification
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_party_identification where dbt_run_ts = (select max(dbt_run_ts) from sat_party_identification);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_party_identification) where dbt_run_ts = (select max(dbt_run_ts) from sat_party_identification) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_party_identification group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 20. sat_party_provider_capability
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY     Multi-active key: FACILITY_CODE
--   Hub        : HUB_PARTY
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_party_provider_capability
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_party_provider_capability limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_party_provider_capability group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, FACILITY_CODE, load_datetime, count(*) from sat_party_provider_capability group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, FACILITY_CODE from sat_party_provider_capability where FACILITY_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_party_provider_capability group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_party_provider_capability group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_party_provider_capability');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_party_provider_capability');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_party_provider_capability');

-- #################################################################################################
-- ## 21. sat_policy_cancellation
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_policy_cancellation
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_policy_cancellation limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_policy_cancellation group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_cancellation group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_cancellation) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_cancellation');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_cancellation');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_cancellation');

-- #################################################################################################
-- ## 22. sat_policy_discount_loading_applied
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY     Multi-active key: ITEM_CODE
--   Hub        : HUB_POLICY
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_policy_discount_loading_applied
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_policy_discount_loading_applied limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_policy_discount_loading_applied group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, ITEM_CODE, load_datetime, count(*) from sat_policy_discount_loading_applied group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, ITEM_CODE from sat_policy_discount_loading_applied where ITEM_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_policy_discount_loading_applied group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_policy_discount_loading_applied group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_discount_loading_applied');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_discount_loading_applied');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_discount_loading_applied');

-- #################################################################################################
-- ## 23. sat_policy_intermediary_split
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY     Multi-active key: INTERMEDIARY_REFERENCE
--   Hub        : HUB_POLICY
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_policy_intermediary_split
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_policy_intermediary_split limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_policy_intermediary_split group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, INTERMEDIARY_REFERENCE, load_datetime, count(*) from sat_policy_intermediary_split group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, INTERMEDIARY_REFERENCE from sat_policy_intermediary_split where INTERMEDIARY_REFERENCE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_policy_intermediary_split group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_policy_intermediary_split group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_intermediary_split');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_intermediary_split');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_intermediary_split');

-- #################################################################################################
-- ## 24. sat_policy_servicing_summary
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_policy_servicing_summary
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_policy_servicing_summary limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_policy_servicing_summary group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_policy_servicing_summary group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_policy_servicing_summary) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_servicing_summary');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_servicing_summary');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_servicing_summary');

-- #################################################################################################
-- ## 25. sat_policy_tax_head
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY     Multi-active key: TAX_HEAD_CODE
--   Hub        : HUB_POLICY
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_policy_tax_head
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_policy_tax_head limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct POLICY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_policy_tax_head group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select POLICY_SYSTEM_HKEY, TAX_HEAD_CODE, load_datetime, count(*) from sat_policy_tax_head group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, TAX_HEAD_CODE from sat_policy_tax_head where TAX_HEAD_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_policy_tax_head group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select POLICY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_policy_tax_head group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_policy_tax_head');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_policy_tax_head');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_policy_tax_head');

-- #################################################################################################
-- ## 26. sat_product_rating_factor
-- #################################################################################################
--   Key        : PRODUCT_SYSTEM_HKEY     Multi-active key: ACTIVE_SEQUENCE_NUMBER
--   Hub        : HUB_PRODUCT
--   Type       : Multi-active
--   Systems    : OPUS      LOBs: Opus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_product_rating_factor
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_product_rating_factor limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PRODUCT_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PRODUCT_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_product_rating_factor group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select PRODUCT_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_product_rating_factor group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select PRODUCT_SYSTEM_HKEY, load_datetime, ACTIVE_SEQUENCE_NUMBER from sat_product_rating_factor where ACTIVE_SEQUENCE_NUMBER is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select PRODUCT_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_product_rating_factor group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PRODUCT_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_product_rating_factor group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_product_rating_factor');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_product_rating_factor');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_product_rating_factor');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PRODUCT_SYSTEM_HKEY) as keys_before, count(distinct PRODUCT_SYSTEM_HKEY, load_datetime) as sets_before, max(dbt_run_ts) as last_run from sat_product_rating_factor;
-- >>> now run:  dbt run --select sat_product_rating_factor
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_product_rating_factor where dbt_run_ts = (select max(dbt_run_ts) from sat_product_rating_factor);
-- D3. sets re-inserted although nothing changed: 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, max(dbt_run_ts) as dbt_run_ts, hash_agg(hashdiff) as set_fp from sat_product_rating_factor group by 1, 2) q
  qualify lag(set_fp) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) = set_fp and dbt_run_ts = (select max(dbt_run_ts) from sat_product_rating_factor);
-- D4. duplicates after the rerun: 0 rows expected
select PRODUCT_SYSTEM_HKEY, ACTIVE_SEQUENCE_NUMBER, load_datetime, count(*) from sat_product_rating_factor group by 1, 2, 3 having count(*) > 1;

-- #################################################################################################
-- ## 27. sat_product_terms
-- #################################################################################################
--   Key        : PRODUCT_SYSTEM_HKEY
--   Hub        : HUB_PRODUCT
--   Type       : Standard
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Travel, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_product_terms
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_product_terms limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PRODUCT_SYSTEM_HKEY) as keys_ from sat_product_terms group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PRODUCT_SYSTEM_HKEY, load_datetime, count(*) from sat_product_terms group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_product_terms) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_product_terms');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_product_terms');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_product_terms');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PRODUCT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_product_terms;
-- >>> now run:  dbt run --select sat_product_terms
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_product_terms where dbt_run_ts = (select max(dbt_run_ts) from sat_product_terms);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select PRODUCT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PRODUCT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_product_terms) where dbt_run_ts = (select max(dbt_run_ts) from sat_product_terms) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select PRODUCT_SYSTEM_HKEY, load_datetime, count(*) from sat_product_terms group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 28. sat_quote_rating
-- #################################################################################################
--   Key        : QUOTE_SYSTEM_HKEY
--   Hub        : HUB_QUOTE
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_quote_rating
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_quote_rating limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_quote_rating group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_quote_rating group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_quote_rating) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_quote_rating');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_quote_rating');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_quote_rating');

-- #################################################################################################
-- ## 29. sat_quote_rating_input
-- #################################################################################################
--   Key        : QUOTE_SYSTEM_HKEY     Multi-active key: FACTOR_CODE
--   Hub        : HUB_QUOTE
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_quote_rating_input
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_quote_rating_input limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct QUOTE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_quote_rating_input group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, FACTOR_CODE, load_datetime, count(*) from sat_quote_rating_input group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, FACTOR_CODE from sat_quote_rating_input where FACTOR_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_quote_rating_input group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select QUOTE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_quote_rating_input group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_quote_rating_input');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_quote_rating_input');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_quote_rating_input');

-- #################################################################################################
-- ## 30. sat_risk_health_member_medical
-- #################################################################################################
--   Key        : RISK_OBJECT_SYSTEM_HKEY     Multi-active key: CONDITION_CODE, MEMBER_REFERENCE
--   Hub        : HUB_RISK_OBJECT
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_risk_health_member_medical
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_risk_health_member_medical limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct RISK_OBJECT_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_risk_health_member_medical group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, CONDITION_CODE, MEMBER_REFERENCE, load_datetime, count(*) from sat_risk_health_member_medical group by 1, 2, 3, 4 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, CONDITION_CODE, MEMBER_REFERENCE from sat_risk_health_member_medical where CONDITION_CODE is null or MEMBER_REFERENCE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_risk_health_member_medical group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_risk_health_member_medical group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_risk_health_member_medical');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_risk_health_member_medical');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_risk_health_member_medical');

-- #################################################################################################
-- ## 31. sat_risk_object_valuation
-- #################################################################################################
--   Key        : RISK_OBJECT_SYSTEM_HKEY
--   Hub        : HUB_RISK_OBJECT
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_risk_object_valuation
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_risk_object_valuation limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_risk_object_valuation group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_risk_object_valuation group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_risk_object_valuation) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_risk_object_valuation');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_risk_object_valuation');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_risk_object_valuation');

-- #################################################################################################
-- ## 32. sat_risk_person_travel
-- #################################################################################################
--   Key        : RISK_OBJECT_SYSTEM_HKEY
--   Hub        : HUB_RISK_OBJECT
--   Type       : Standard
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Travel, Maximus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_risk_person_travel
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_risk_person_travel limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_risk_person_travel group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_risk_person_travel group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_risk_person_travel) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_risk_person_travel');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_risk_person_travel');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_risk_person_travel');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_risk_person_travel;
-- >>> now run:  dbt run --select sat_risk_person_travel
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_risk_person_travel where dbt_run_ts = (select max(dbt_run_ts) from sat_risk_person_travel);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_risk_person_travel) where dbt_run_ts = (select max(dbt_run_ts) from sat_risk_person_travel) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_risk_person_travel group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 33. sat_aug_claim_document_reminder
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY     Multi-active key: REMINDER_SEQUENCE, REQUIREMENT_TYPE_NAME
--   Hub        : HUB_CLAIM
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_claim_document_reminder
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_claim_document_reminder limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct CLAIM_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_claim_document_reminder group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select CLAIM_SYSTEM_HKEY, REMINDER_SEQUENCE, REQUIREMENT_TYPE_NAME, load_datetime, count(*) from sat_aug_claim_document_reminder group by 1, 2, 3, 4 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, REMINDER_SEQUENCE, REQUIREMENT_TYPE_NAME from sat_aug_claim_document_reminder where REMINDER_SEQUENCE is null or REQUIREMENT_TYPE_NAME is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_claim_document_reminder group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select CLAIM_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_claim_document_reminder group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_document_reminder');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_document_reminder');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_document_reminder');

-- #################################################################################################
-- ## 34. sat_aug_claim_expense_line
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_claim_expense_line
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_claim_expense_line limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_aug_claim_expense_line group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_expense_line group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_expense_line) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_expense_line');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_expense_line');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_expense_line');

-- #################################################################################################
-- ## 35. sat_aug_claim_tpa_interaction
-- #################################################################################################
--   Key        : CLAIM_SYSTEM_HKEY
--   Hub        : HUB_CLAIM
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_claim_tpa_interaction
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_claim_tpa_interaction limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct CLAIM_SYSTEM_HKEY) as keys_ from sat_aug_claim_tpa_interaction group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select CLAIM_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_claim_tpa_interaction group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select CLAIM_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by CLAIM_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_claim_tpa_interaction) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_claim_tpa_interaction');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_claim_tpa_interaction');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_claim_tpa_interaction');

-- #################################################################################################
-- ## 36. sat_aug_coverage_rating
-- #################################################################################################
--   Key        : COVERAGE_SYSTEM_HKEY
--   Hub        : HUB_COVERAGE
--   Type       : Standard
--   Systems    : OPUS      LOBs: Opus Travel
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_coverage_rating
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_coverage_rating limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct COVERAGE_SYSTEM_HKEY) as keys_ from sat_aug_coverage_rating group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select COVERAGE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_coverage_rating group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_coverage_rating) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_coverage_rating');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_coverage_rating');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_coverage_rating');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct COVERAGE_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_coverage_rating;
-- >>> now run:  dbt run --select sat_aug_coverage_rating
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_coverage_rating where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_coverage_rating);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select COVERAGE_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by COVERAGE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_coverage_rating) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_coverage_rating) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select COVERAGE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_coverage_rating group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 37. sat_aug_document_requirement_reminder
-- #################################################################################################
--   Key        : DOCUMENT_SYSTEM_HKEY     Multi-active key: REMINDER_SEQUENCE
--   Hub        : HUB_DOCUMENT
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_document_requirement_reminder
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_document_requirement_reminder limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct DOCUMENT_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct DOCUMENT_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_document_requirement_reminder group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, REMINDER_SEQUENCE, load_datetime, count(*) from sat_aug_document_requirement_reminder group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, load_datetime, REMINDER_SEQUENCE from sat_aug_document_requirement_reminder where REMINDER_SEQUENCE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select DOCUMENT_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_document_requirement_reminder group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select DOCUMENT_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by DOCUMENT_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select DOCUMENT_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_document_requirement_reminder group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_document_requirement_reminder');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_document_requirement_reminder');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_document_requirement_reminder');

-- #################################################################################################
-- ## 38. sat_aug_kyc_policy
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : OPUS      LOBs: Opus Partner
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_kyc_policy
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_kyc_policy limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_kyc_policy group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_kyc_policy group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_kyc_policy) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_kyc_policy');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_kyc_policy');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_kyc_policy');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct POLICY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_kyc_policy;
-- >>> now run:  dbt run --select sat_aug_kyc_policy
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_kyc_policy where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_kyc_policy);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_kyc_policy) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_kyc_policy) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_kyc_policy group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 39. sat_aug_lnk_party_role_core
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : OPUS + MAXIMUS      LOBs: Opus Travel, Maximus Partner
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_lnk_party_role_core
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_lnk_party_role_core limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_lnk_party_role_core group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_lnk_party_role_core group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_lnk_party_role_core) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_lnk_party_role_core');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_lnk_party_role_core');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_lnk_party_role_core');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct PARTY_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_lnk_party_role_core;
-- >>> now run:  dbt run --select sat_aug_lnk_party_role_core
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_lnk_party_role_core where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_lnk_party_role_core);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_lnk_party_role_core) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_lnk_party_role_core) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_lnk_party_role_core group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 40. sat_aug_location
-- #################################################################################################
--   Key        : LOCATION_SYSTEM_HKEY
--   Hub        : HUB_LOCATION
--   Type       : Standard
--   Systems    : OPUS      LOBs: Opus Partner
--   Incremental: YES - sat loads Opus
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_location
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : 
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_location limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct LOCATION_SYSTEM_HKEY) as keys_ from sat_aug_location group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_location group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_location) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_location');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_location');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_location');
-- ---- D. INCREMENTAL CHECK (Opus sats only) -------------------------------------------------
-- D1. BEFORE the rerun: note the numbers
select count(*) as rows_before, count(distinct LOCATION_SYSTEM_HKEY) as keys_before, max(dbt_run_ts) as last_run from sat_aug_location;
-- >>> now run:  dbt run --select sat_aug_location
-- D2. AFTER the rerun: new_rows = 0 if the source did not change
select count(*) as new_rows from sat_aug_location where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_location);
-- D3. rows re-inserted although nothing changed: 0 rows expected
select * from (select LOCATION_SYSTEM_HKEY, load_datetime, dbt_run_ts, hashdiff, lag(hashdiff) over (partition by LOCATION_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_location) where dbt_run_ts = (select max(dbt_run_ts) from sat_aug_location) and hashdiff = prev_hashdiff;
-- D4. duplicates after the rerun: 0 rows expected
select LOCATION_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_location group by 1, 2 having count(*) > 1;

-- #################################################################################################
-- ## 41. sat_aug_party_amendment_endorsement
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_amendment_endorsement
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_amendment_endorsement limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_amendment_endorsement group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_amendment_endorsement group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_amendment_endorsement) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_amendment_endorsement');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_amendment_endorsement');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_amendment_endorsement');

-- #################################################################################################
-- ## 42. sat_aug_party_contact_address_link
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY     Multi-active key: ADDRESS_USAGE_TYPE_CK
--   Hub        : HUB_PARTY
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Partner, Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_contact_address_link
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_contact_address_link limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct PARTY_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_party_contact_address_link group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select PARTY_SYSTEM_HKEY, ADDRESS_USAGE_TYPE_CK, load_datetime, count(*) from sat_aug_party_contact_address_link group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, ADDRESS_USAGE_TYPE_CK from sat_aug_party_contact_address_link where ADDRESS_USAGE_TYPE_CK is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_party_contact_address_link group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select PARTY_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_party_contact_address_link group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_contact_address_link');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_contact_address_link');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_contact_address_link');

-- #################################################################################################
-- ## 43. sat_aug_party_driving
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_driving
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_driving limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_driving group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_driving group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_driving) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_driving');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_driving');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_driving');

-- #################################################################################################
-- ## 44. sat_aug_party_group_scheme
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner, Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_group_scheme
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_group_scheme limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_group_scheme group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_group_scheme group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_group_scheme) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_group_scheme');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_group_scheme');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_group_scheme');

-- #################################################################################################
-- ## 45. sat_aug_party_marketing
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_marketing
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_marketing limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_marketing group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_marketing group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_marketing) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_marketing');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_marketing');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_marketing');

-- #################################################################################################
-- ## 46. sat_aug_party_relationship_profile
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_relationship_profile
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_relationship_profile limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_relationship_profile group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_relationship_profile group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_relationship_profile) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_relationship_profile');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_relationship_profile');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_relationship_profile');

-- #################################################################################################
-- ## 47. sat_aug_party_vehicle_owner
-- #################################################################################################
--   Key        : PARTY_SYSTEM_HKEY
--   Hub        : HUB_PARTY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Partner
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_party_vehicle_owner
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_party_vehicle_owner limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct PARTY_SYSTEM_HKEY) as keys_ from sat_aug_party_vehicle_owner group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select PARTY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_party_vehicle_owner group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select PARTY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by PARTY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_party_vehicle_owner) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_party_vehicle_owner');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_party_vehicle_owner');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_party_vehicle_owner');

-- #################################################################################################
-- ## 48. sat_aug_policy_health_declaration
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_policy_health_declaration
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_policy_health_declaration limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_policy_health_declaration group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_health_declaration group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_health_declaration) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_health_declaration');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_health_declaration');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_health_declaration');

-- #################################################################################################
-- ## 49. sat_aug_policy_renewal
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_policy_renewal
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_policy_renewal limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_policy_renewal group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_renewal group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_renewal) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_renewal');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_renewal');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_renewal');

-- #################################################################################################
-- ## 50. sat_aug_policy_work_item
-- #################################################################################################
--   Key        : POLICY_SYSTEM_HKEY
--   Hub        : HUB_POLICY
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_policy_work_item
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_policy_work_item limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct POLICY_SYSTEM_HKEY) as keys_ from sat_aug_policy_work_item group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select POLICY_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_policy_work_item group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select POLICY_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by POLICY_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_policy_work_item) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_policy_work_item');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_policy_work_item');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_policy_work_item');

-- #################################################################################################
-- ## 51. sat_aug_quote_coverage_schedule
-- #################################################################################################
--   Key        : QUOTE_SYSTEM_HKEY     Multi-active key: COVERAGE_REFERENCE
--   Hub        : HUB_QUOTE
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_quote_coverage_schedule
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_quote_coverage_schedule limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct QUOTE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_quote_coverage_schedule group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, COVERAGE_REFERENCE, load_datetime, count(*) from sat_aug_quote_coverage_schedule group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, COVERAGE_REFERENCE from sat_aug_quote_coverage_schedule where COVERAGE_REFERENCE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_quote_coverage_schedule group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select QUOTE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_quote_coverage_schedule group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_coverage_schedule');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_coverage_schedule');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_coverage_schedule');

-- #################################################################################################
-- ## 52. sat_aug_quote_premium_head
-- #################################################################################################
--   Key        : QUOTE_SYSTEM_HKEY     Multi-active key: PREMIUM_HEAD_CODE
--   Hub        : HUB_QUOTE
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_quote_premium_head
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_quote_premium_head limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct QUOTE_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_quote_premium_head group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select QUOTE_SYSTEM_HKEY, PREMIUM_HEAD_CODE, load_datetime, count(*) from sat_aug_quote_premium_head group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, PREMIUM_HEAD_CODE from sat_aug_quote_premium_head where PREMIUM_HEAD_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_quote_premium_head group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select QUOTE_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_quote_premium_head group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_premium_head');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_premium_head');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_premium_head');

-- #################################################################################################
-- ## 53. sat_aug_quote_terms
-- #################################################################################################
--   Key        : QUOTE_SYSTEM_HKEY
--   Hub        : HUB_QUOTE
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_quote_terms
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_quote_terms limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct QUOTE_SYSTEM_HKEY) as keys_ from sat_aug_quote_terms group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select QUOTE_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_quote_terms group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select QUOTE_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by QUOTE_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_quote_terms) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_quote_terms');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_quote_terms');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_quote_terms');

-- #################################################################################################
-- ## 54. sat_aug_risk_object_premium
-- #################################################################################################
--   Key        : RISK_OBJECT_SYSTEM_HKEY
--   Hub        : HUB_RISK_OBJECT
--   Type       : Standard
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_risk_object_premium
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Same version loaded twice : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_risk_object_premium limit 100;
-- A. systems loaded: OPUS / MAXIMUS
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_ from sat_aug_risk_object_premium group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + load time: 0 rows expected (a key with history has many rows; that is correct)
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) from sat_aug_risk_object_premium group by 1, 2 having count(*) > 1;
-- B2. same version loaded twice in a row (hashdiff repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, lag(hashdiff) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_hashdiff from sat_aug_risk_object_premium) where hashdiff = prev_hashdiff;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_risk_object_premium');
-- C2. pk check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_risk_object_premium');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_risk_object_premium');

-- #################################################################################################
-- ## 55. sat_aug_risk_travel_cover_terms
-- #################################################################################################
--   Key        : RISK_OBJECT_SYSTEM_HKEY     Multi-active key: SUB_COVER_CODE
--   Hub        : HUB_RISK_OBJECT
--   Type       : Multi-active
--   Systems    : MAXIMUS      LOBs: Maximus Travel
--   Incremental: NO - Maximus only, step D skipped
--
-- >>> RESULT SUMMARY (fill in, then copy to the tracker comments)
--   sat_aug_risk_travel_cover_terms
--   A. Systems loaded             : 
--   B1. Duplicate key + load time : 
--   B2. Multi-active key NULL     : 
--   B3. Same row twice in a set   : 
--   B4. Same set loaded twice     : 
--   C1. Column null check         : 
--   C2. PK check                  : 
--   C3. Orphan check              : 
--   D.  Incremental               : N/A (Maximus only)
--   OVERALL (PASS / FAIL)         : 
--   Remarks                       : 
--
-- ---- A. DATA PREVIEW AND SYSTEMS ------------------------------------------------------------
select * from sat_aug_risk_travel_cover_terms limit 100;
-- A. systems loaded: OPUS / MAXIMUS (rows per key per load = size of the multi-active set)
select source_system, count(*) as rows_, count(distinct RISK_OBJECT_SYSTEM_HKEY) as keys_, round(count(*) / nullif(count(distinct RISK_OBJECT_SYSTEM_HKEY, load_datetime), 0), 2) as avg_set_size from sat_aug_risk_travel_cover_terms group by 1;
-- ---- B. DUPLICATE AND HASHDIFF CHECKS --------------------------------------------------------
-- B1. duplicate key + multi-active key + load time: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, SUB_COVER_CODE, load_datetime, count(*) from sat_aug_risk_travel_cover_terms group by 1, 2, 3 having count(*) > 1;
-- B2. multi-active key NULL: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, SUB_COVER_CODE from sat_aug_risk_travel_cover_terms where SUB_COVER_CODE is null limit 100;
-- B3. same row (same HASHDIFF) twice in one set: 0 rows expected
select RISK_OBJECT_SYSTEM_HKEY, load_datetime, hashdiff, count(*) from sat_aug_risk_travel_cover_terms group by 1, 2, 3 having count(*) > 1;
-- B4. same set loaded twice in a row (set fingerprint repeats): 0 rows expected
select * from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, set_rows, set_fp, lag(set_fp) over (partition by RISK_OBJECT_SYSTEM_HKEY order by load_datetime) as prev_set_fp from (select RISK_OBJECT_SYSTEM_HKEY, load_datetime, count(*) as set_rows, hash_agg(hashdiff) as set_fp from sat_aug_risk_travel_cover_terms group by 1, 2)) where set_fp = prev_set_fp;
-- ---- C. PROCEDURE CHECKS (column null / PK / orphan) ------------------------------------------
-- C1. column null check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SAT_COLUMN_CHECK('BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL.sat_aug_risk_travel_cover_terms');
-- C2. pk check: PASS (if it groups by key only it flags normal multi-active rows: use B1 instead)
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK('sat_aug_risk_travel_cover_terms');
-- C3. orphan check: PASS
CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_risk_travel_cover_terms');


