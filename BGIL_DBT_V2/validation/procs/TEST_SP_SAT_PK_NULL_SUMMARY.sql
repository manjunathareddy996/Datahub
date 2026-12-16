-- PK null check for EVERY satellite in BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL, written live to one table:
--
--     BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--
-- One row per sat leg (sat -> STITCH_/UNION_ feed -> lob sat -> stg2 -> key expression -> feeder model).
-- Each row is inserted (and committed) as soon as that key is checked, so you can watch progress from another tab:
--     SELECT * FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK ORDER BY CHECKED_AT DESC;
-- The table is emptied at the start of every CALL.
--
-- KEY_EXPR is the COMPLETE key expression as compiled (CASE ... END, coalesce, concat, ...). A row counts as NULL when
-- the whole expression is NULL, blank (empty / spaces) or '-'.
-- Speed: a (feeder, key expression) already counted in this run is copied, not counted again (COUNT_SOURCE = 'CACHED').
--
-- Usage:  CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

CREATE TABLE IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK (
    SAT_NAME      VARCHAR,          -- merged sat in TRANSACTIONAL
    PK_COLUMN     VARCHAR,          -- parent hash key, e.g. PARTY_HKEY
    KEY_EXPR      VARCHAR,          -- full expression the PK is hashed from
    SOURCE_TABLE  VARCHAR,          -- fully qualified raw source table (from the stg1 DDL)
    FEEDER_MODEL  VARCHAR,          -- fully qualified model the expression is evaluated on
    STG2_MODEL    VARCHAR,
    TOTAL_COUNT   NUMBER(38,0),
    NULL_COUNT    NUMBER(38,0),     -- NULL / blank / '-'
    NULL_PCT      NUMBER(6,2),
    NOTE          VARCHAR,          -- error / not-found reason, or CACHED
    CHECKED_AT    TIMESTAMP_NTZ
);

CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    db        VARCHAR DEFAULT 'BAGIC_PREPROD_CURATED_DB';
    sat       VARCHAR;
    stem      VARCHAR;
    hkey      VARCHAR;
    nk        VARCHAR;
    feed      VARCHAR;
    feed_ddl  VARCHAR;
    i         INTEGER;
    n         INTEGER;
    ref_name  VARCHAR;
    lob_sat   VARCHAR;
    stg2      VARCHAR;
    stg2_ddl  VARCHAR;
    stg2_src  VARCHAR;
    ls_ddl    VARCHAR;
    expr      VARCHAR;
    feeder    VARCHAR;
    s_model   VARCHAR;
    s_ddl     VARCHAR;
    src_tbl   VARCHAR;
    note      VARCHAR;
    q         VARCHAR;
    qid       VARCHAR;
    err       VARCHAR;
    sats    CURSOR FOR
        SELECT TABLE_NAME
          FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
         WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME LIKE 'SAT\\_%' ESCAPE '\\'
         ORDER BY TABLE_NAME;
    legs    CURSOR FOR SELECT DISTINCT STG2_MODEL FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG;
    feeds   CURSOR FOR SELECT STG2_MODEL, FEEDER_MODEL, KEY_EXPR, NOTE FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED;
BEGIN
    TRUNCATE TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG  (STG2_MODEL VARCHAR);
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED (
        STG2_MODEL VARCHAR, FEEDER_MODEL VARCHAR, KEY_EXPR VARCHAR, NOTE VARCHAR);

    FOR s IN sats DO
        sat := s.TABLE_NAME;
        hkey := NULL;
        BEGIN
            DELETE FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG;
            DELETE FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED;
            stem := REGEXP_REPLACE(sat, '^SAT_', '');
            feed := NULL;

            ------------------------------------------------------------------------------------------
            -- 1. Parent key: <PARENT>_SYSTEM_HKEY -> <PARENT>_HKEY -> <PARENT>_NK
            ------------------------------------------------------------------------------------------
            SELECT MAX(REPLACE(COLUMN_NAME, '_SYSTEM_HKEY', '_HKEY')) INTO :hkey
              FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
             WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME = :sat AND COLUMN_NAME LIKE '%SYSTEM_HKEY';
            IF (hkey IS NULL) THEN
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (NULL, NULL, NULL, 'NO *_SYSTEM_HKEY COLUMN IN SAT');
            ELSE
                nk := REGEXP_REPLACE(hkey, '_HKEY$', '_NK');

                --------------------------------------------------------------------------------------
                -- 2. Feed view -> legs (lob sat -> its stg2, or stg2 directly)
                --------------------------------------------------------------------------------------
                SELECT MAX(TABLE_NAME) INTO :feed
                  FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
                 WHERE TABLE_SCHEMA = 'INTERMEDIATE'
                   AND TABLE_NAME IN ('STITCH_' || :stem, 'UNION_' || :stem, 'UNION_' || REGEXP_REPLACE(:stem, '^LNK_', ''));
                IF (feed IS NULL) THEN
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                    VALUES (NULL, NULL, NULL, 'FEED VIEW NOT FOUND: INTERMEDIATE.STITCH_' || :stem || ' / UNION_' || :stem);
                ELSE
                    SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :feed) INTO :feed_ddl;
                    i := 1;
                    LOOP
                        ref_name := UPPER(REGEXP_SUBSTR(feed_ddl, 'INTERMEDIATE\\.((SAT|STG2)_[A-Z0-9_]+)', 1, i, 'ie', 1));
                        IF (ref_name IS NULL) THEN BREAK; END IF;
                        IF (STARTSWITH(ref_name, 'STG2_')) THEN
                            stg2 := ref_name;
                        ELSE
                            lob_sat := ref_name;
                            stg2 := 'STG2_'
                                 || DECODE(REGEXP_SUBSTR(lob_sat, '(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$'),
                                           'MAXI_TRV', 'MT', 'MAXI_PRTNR', 'MP', 'OPUS_TRV', 'OT', 'OPUS_PRTNR', 'OP')
                                 || '__'
                                 || REGEXP_REPLACE(REGEXP_REPLACE(lob_sat, '^SAT_', ''), '_(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$', '');
                        END IF;
                        INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG VALUES (:stg2);
                        i := i + 1;
                    END LOOP;

                    ----------------------------------------------------------------------------------
                    -- 3. Per stg2: key expression(s) and the model each one is evaluated on
                    ----------------------------------------------------------------------------------
                    FOR leg IN legs DO
                        stg2 := leg.STG2_MODEL;
                        BEGIN
                            SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :stg2) INTO :stg2_ddl;
                            stg2_src := UPPER(REGEXP_SUBSTR(stg2_ddl,
                                          'INTERMEDIATE\\.((STG|RESOLVED|STITCH|UNPIVOT|UP|STAGE)[A-Z0-9_]*)', 1, 1, 'ie', 1));

                            IF (STARTSWITH(stg2_src, 'STITCH_')) THEN
                                -- lob stitch: one "<key expr> as parent_bk" per feeder; feeder = first "from db.schema.model" after it
                                SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :stg2_src) INTO :ls_ddl;
                                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                                SELECT :stg2,
                                       UPPER(REPLACE(SPLIT_PART(first_from, '.', -1), '"', '')),
                                       TRIM(REVERSE(LEFT(REVERSE(chunk), POSITION('tceles' IN LOWER(REVERSE(chunk))) - 1))),
                                       NULL
                                  FROM (
                                        SELECT f.VALUE::VARCHAR AS chunk,
                                               REGEXP_SUBSTR(LEAD(f.VALUE::VARCHAR) OVER (ORDER BY f.INDEX),
                                                             '\\sfrom\\s+([A-Za-z0-9_."]+)', 1, 1, 'ie', 1) AS first_from
                                          FROM TABLE(FLATTEN(INPUT => SPLIT(
                                               REGEXP_REPLACE(:ls_ddl, '\\s+as\\s+parent_bk\\s*,', '~#PBK#~', 1, 0, 'i'), '~#PBK#~'))) f
                                       )
                                 WHERE first_from LIKE '%.%.%'
                                   AND POSITION('tceles' IN LOWER(REVERSE(chunk))) > 0;
                            ELSE
                                -- stg2 on stg1 / resolver: <PARENT>_NK = '<HUB>|' || (<key expr>) on one line of the compiled view
                                expr := REGEXP_SUBSTR(stg2_ddl, '[^\\n]*\\sAS\\s+"?' || nk || '"?[ ,]*\\n', 1, 1, 'i');
                                expr := REGEXP_REPLACE(expr, '\\s+AS\\s+"?' || nk || '"?[ ,]*\\n$', '', 1, 0, 'i');
                                expr := TRIM(REGEXP_REPLACE(expr, '^[ \\t,]*''[^'']*''\\s*\\|\\|\\s*', ''));
                                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                                VALUES (:stg2, :stg2_src, NULLIF(:expr, ''),
                                        IFF(:expr IS NULL OR :expr = '', 'KEY EXPRESSION ' || :nk || ' NOT FOUND IN STG2', NULL));
                            END IF;
                        EXCEPTION WHEN OTHER THEN
                            err := SQLERRM;
                            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (:stg2, NULL, NULL, 'ERROR READING STG2: ' || :err);
                        END;
                    END FOR;
                END IF;
            END IF;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (NULL, NULL, NULL, 'ERROR: ' || :err);
        END;

        ----------------------------------------------------------------------------------------------
        -- 4. Count each key of this sat and write it to SAT_PK_NULL_CHECK right away
        ----------------------------------------------------------------------------------------------
        FOR fd IN feeds DO
            stg2   := fd.STG2_MODEL;
            feeder := fd.FEEDER_MODEL;
            expr   := fd.KEY_EXPR;
            note   := fd.NOTE;
            BEGIN
                IF (note IS NOT NULL OR feeder IS NULL OR expr IS NULL) THEN
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                    VALUES (:sat, :hkey, :expr, NULL, IFF(:feeder IS NULL, NULL, :db || '.INTERMEDIATE.' || :feeder),
                            :stg2, NULL, NULL, NULL, COALESCE(:note, 'NO FEEDER / KEY EXPRESSION FOUND'),
                            CURRENT_TIMESTAMP()::TIMESTAMP_NTZ);
                ELSE
                    -- already counted in this run? copy it
                    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                     WHERE FEEDER_MODEL = :db || '.INTERMEDIATE.' || :feeder AND KEY_EXPR = :expr AND TOTAL_COUNT IS NOT NULL;
                    IF (n > 0) THEN
                        INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                        SELECT :sat, :hkey, :expr, SOURCE_TABLE, FEEDER_MODEL, :stg2, TOTAL_COUNT, NULL_COUNT, NULL_PCT,
                               'CACHED', CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
                          FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                         WHERE FEEDER_MODEL = :db || '.INTERMEDIATE.' || :feeder AND KEY_EXPR = :expr AND TOTAL_COUNT IS NOT NULL
                         LIMIT 1;
                    ELSE
                        -- raw source table: first "from db.schema.table" in the stg1 DDL (a resolver reads its stg1)
                        src_tbl := NULL;
                        BEGIN
                            s_model := REGEXP_REPLACE(feeder, '^RESOLVED_', 'STG_');
                            SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :s_model) INTO :s_ddl;
                            src_tbl := UPPER(REPLACE(REGEXP_SUBSTR(s_ddl,
                                         '\\sfrom\\s+([A-Za-z0-9_$"]+\\.[A-Za-z0-9_$"]+\\.[A-Za-z0-9_$"]+)', 1, 1, 'ie', 1), '"', ''));
                        EXCEPTION WHEN OTHER THEN
                            src_tbl := NULL;
                        END;

                        q := 'SELECT COUNT(*) AS TOTAL_COUNT, '
                          || 'COUNT_IF(NULLIF(NULLIF(TRIM(TO_VARCHAR(' || expr || ')), ''''), ''-'') IS NULL) AS NULL_COUNT '
                          || 'FROM ' || db || '.INTERMEDIATE.' || feeder;
                        EXECUTE IMMEDIATE :q;
                        qid := SQLID;
                        INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                        SELECT :sat, :hkey, :expr, :src_tbl, :db || '.INTERMEDIATE.' || :feeder, :stg2,
                               r.TOTAL_COUNT, r.NULL_COUNT,
                               ROUND(100 * r.NULL_COUNT / NULLIF(r.TOTAL_COUNT, 0), 2),
                               NULL, CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
                          FROM TABLE(RESULT_SCAN(:qid)) r;
                    END IF;
                END IF;
            EXCEPTION WHEN OTHER THEN
                err := SQLERRM;
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                VALUES (:sat, :hkey, :expr, :src_tbl, :db || '.INTERMEDIATE.' || :feeder, :stg2, NULL, NULL, NULL,
                        'ERROR EVALUATING KEY: ' || :err, CURRENT_TIMESTAMP()::TIMESTAMP_NTZ);
            END;
        END FOR;
    END FOR;

    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;
    RETURN 'DONE: ' || n || ' row(s) in BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK';
END;
$$;

-- Run:
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

-- Live progress (another worksheet, while it runs):
-- SELECT COUNT(DISTINCT SAT_NAME) AS SATS_DONE, COUNT(*) AS ROWS_DONE, MAX(CHECKED_AT) AS LAST_CHECK
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

-- Result: each PK expression with its source and counts, worst first
-- SELECT SAT_NAME, PK_COLUMN, KEY_EXPR, SOURCE_TABLE, TOTAL_COUNT, NULL_COUNT, NULL_PCT, NOTE
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--  ORDER BY NULL_PCT DESC NULLS LAST, SAT_NAME;
