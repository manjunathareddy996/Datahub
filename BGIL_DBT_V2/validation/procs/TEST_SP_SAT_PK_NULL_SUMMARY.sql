-- PK null summary for EVERY satellite in BAGIC_PREPROD_CURATED_DB.TRANSACTIONAL, in one call.
-- Same key discovery as TEST_SP_SAT_PK_CHECK (sat -> STITCH_/UNION_ feed -> lob sats -> stg2 -> key expression,
-- lob stitches split per feeder on "as parent_bk"), run for all SAT_% tables at once.
-- The COMPLETE key expression (e.g. a CASE ... END, coalesce, concat) is evaluated on the model it reads from,
-- and a row counts as NULL when the expression is NULL, blank (empty / spaces) or '-'.
-- Each (feeder, key expression) is counted once, even when several sats share it.
--
-- Output (4 columns):
--   SOURCE      fully qualified raw source table (from the stg1 DDL), e.g. BAGIC_PROD_MIRROR_DB.MAXI_RAW.PD_PROP_SP_PV.
--               When one table has more than one key, " | VIA <feeder> | KEY: <expr>" is added so rows stay distinct.
--               Sats / legs that could not be resolved come out as "<fqn> | <reason>" with NULL counts.
--   TOTAL_COUNT rows in the source (feeder model)
--   NULL_COUNT  rows whose key is NULL / blank / '-'
--   NULL_PCT    NULL_COUNT * 100 / TOTAL_COUNT
--
-- Usage:  CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY()
RETURNS TABLE ("SOURCE" VARCHAR, "TOTAL_COUNT" NUMBER(38,0), "NULL_COUNT" NUMBER(38,0), "NULL_PCT" NUMBER(6,2))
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
    ref_name  VARCHAR;
    lob_sat   VARCHAR;
    stg2      VARCHAR;
    stg2_ddl  VARCHAR;
    stg2_src  VARCHAR;
    ls_name   VARCHAR;
    ls_ddl    VARCHAR;
    expr      VARCHAR;
    feeder    VARCHAR;
    s_model   VARCHAR;
    s_ddl     VARCHAR;
    src_tbl   VARCHAR;
    q         VARCHAR;
    qid       VARCHAR;
    err       VARCHAR;
    res       RESULTSET;
    sats    CURSOR FOR
        SELECT TABLE_NAME
          FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
         WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME LIKE 'SAT\\_%' ESCAPE '\\'
         ORDER BY TABLE_NAME;
    legs    CURSOR FOR SELECT DISTINCT LOB_SAT, STG2_MODEL FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG;
    stkeys  CURSOR FOR SELECT KEY_EXPR, FEEDER_MODEL FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_STITCH_KEYS;
    evals   CURSOR FOR SELECT FEEDER_MODEL, KEY_EXPR FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL;
BEGIN
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG (LOB_SAT VARCHAR, STG2_MODEL VARCHAR);
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_STITCH_KEYS (KEY_EXPR VARCHAR, FEEDER_MODEL VARCHAR);
    -- one row per sat leg (or a note when the sat / leg could not be resolved)
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED (
        SAT_NAME VARCHAR, STG2_MODEL VARCHAR, FEEDER_MODEL VARCHAR, KEY_EXPR VARCHAR, NOTE VARCHAR);
    -- one row per distinct (feeder, key expression), evaluated once
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL (
        FEEDER_MODEL VARCHAR, KEY_EXPR VARCHAR, SOURCE_FQN VARCHAR,
        TOTAL_COUNT NUMBER, NULL_COUNT NUMBER, NOTE VARCHAR);

    ------------------------------------------------------------------------------------------
    -- 1. Every sat: parent key, feed view, legs, key expression per feeder
    ------------------------------------------------------------------------------------------
    FOR s IN sats DO
        sat := s.TABLE_NAME;
        BEGIN
            stem := REGEXP_REPLACE(sat, '^SAT_', '');
            hkey := NULL;
            feed := NULL;

            -- <PARENT>_SYSTEM_HKEY -> <PARENT>_HKEY -> <PARENT>_NK
            SELECT MAX(REPLACE(COLUMN_NAME, '_SYSTEM_HKEY', '_HKEY')) INTO :hkey
              FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
             WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME = :sat AND COLUMN_NAME LIKE '%SYSTEM_HKEY';
            IF (hkey IS NULL) THEN
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                VALUES (:sat, NULL, NULL, NULL, 'NO *_SYSTEM_HKEY COLUMN');
                CONTINUE;
            END IF;
            nk := REGEXP_REPLACE(hkey, '_HKEY$', '_NK');

            SELECT MAX(TABLE_NAME) INTO :feed
              FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
             WHERE TABLE_SCHEMA = 'INTERMEDIATE'
               AND TABLE_NAME IN ('STITCH_' || :stem, 'UNION_' || :stem, 'UNION_' || REGEXP_REPLACE(:stem, '^LNK_', ''));
            IF (feed IS NULL) THEN
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                VALUES (:sat, NULL, NULL, NULL, 'FEED VIEW NOT FOUND: INTERMEDIATE.STITCH_' || :stem || ' / UNION_' || :stem);
                CONTINUE;
            END IF;

            -- legs: lob sats (-> their stg2) or stg2 models referenced by the feed view
            DELETE FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG;
            SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :feed) INTO :feed_ddl;
            i := 1;
            LOOP
                ref_name := UPPER(REGEXP_SUBSTR(feed_ddl, 'INTERMEDIATE\\.((SAT|STG2)_[A-Z0-9_]+)', 1, i, 'ie', 1));
                IF (ref_name IS NULL) THEN BREAK; END IF;
                IF (STARTSWITH(ref_name, 'STG2_')) THEN
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG VALUES (NULL, :ref_name);
                ELSE
                    lob_sat := ref_name;
                    stg2 := 'STG2_'
                         || DECODE(REGEXP_SUBSTR(lob_sat, '(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$'),
                                   'MAXI_TRV', 'MT', 'MAXI_PRTNR', 'MP', 'OPUS_TRV', 'OT', 'OPUS_PRTNR', 'OP')
                         || '__'
                         || REGEXP_REPLACE(REGEXP_REPLACE(lob_sat, '^SAT_', ''), '_(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$', '');
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_LEG VALUES (:lob_sat, :stg2);
                END IF;
                i := i + 1;
            END LOOP;

            -- per stg2: key expression(s) and the model each one is evaluated on
            FOR leg IN legs DO
                stg2 := leg.STG2_MODEL;
                BEGIN
                    SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :stg2) INTO :stg2_ddl;
                    stg2_src := UPPER(REGEXP_SUBSTR(stg2_ddl, 'INTERMEDIATE\\.((STG|RESOLVED|STITCH|UNPIVOT|UP|STAGE)[A-Z0-9_]*)', 1, 1, 'ie', 1));

                    IF (STARTSWITH(stg2_src, 'STITCH_')) THEN
                        -- lob stitch: one "<key expr> as parent_bk" per feeder; feeder = first "from db.schema.model" after it
                        ls_name := stg2_src;
                        SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :ls_name) INTO :ls_ddl;
                        DELETE FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_STITCH_KEYS;
                        INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_STITCH_KEYS
                        SELECT TRIM(REVERSE(LEFT(REVERSE(chunk), POSITION('tceles' IN LOWER(REVERSE(chunk))) - 1))),
                               UPPER(REPLACE(SPLIT_PART(first_from, '.', -1), '"', ''))
                          FROM (
                                SELECT f.VALUE::VARCHAR AS chunk,
                                       REGEXP_SUBSTR(LEAD(f.VALUE::VARCHAR) OVER (ORDER BY f.INDEX),
                                                     '\\sfrom\\s+([A-Za-z0-9_."]+)', 1, 1, 'ie', 1) AS first_from
                                  FROM TABLE(FLATTEN(INPUT => SPLIT(
                                       REGEXP_REPLACE(:ls_ddl, '\\s+as\\s+parent_bk\\s*,', '~#PBK#~', 1, 0, 'i'), '~#PBK#~'))) f
                               )
                         WHERE first_from LIKE '%.%.%'
                           AND POSITION('tceles' IN LOWER(REVERSE(chunk))) > 0;
                        FOR sk IN stkeys DO
                            expr   := sk.KEY_EXPR;
                            feeder := sk.FEEDER_MODEL;
                            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (:sat, :stg2, :feeder, :expr, NULL);
                        END FOR;
                    ELSE
                        -- stg2 on stg1 / resolver: <PARENT>_NK = '<HUB>|' || (<key expr>) on one line of the compiled view
                        expr := REGEXP_SUBSTR(stg2_ddl, '[^\\n]*\\sAS\\s+"?' || nk || '"?[ ,]*\\n', 1, 1, 'i');
                        expr := REGEXP_REPLACE(expr, '\\s+AS\\s+"?' || nk || '"?[ ,]*\\n$', '', 1, 0, 'i');
                        expr := TRIM(REGEXP_REPLACE(expr, '^[ \\t,]*''[^'']*''\\s*\\|\\|\\s*', ''));
                        IF (expr IS NULL OR expr = '') THEN
                            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                            VALUES (:sat, :stg2, :stg2_src, NULL, 'KEY EXPRESSION ' || :nk || ' NOT FOUND IN ' || :stg2);
                        ELSE
                            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (:sat, :stg2, :stg2_src, :expr, NULL);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHER THEN
                    err := SQLERRM;
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (:sat, :stg2, NULL, NULL, 'ERROR: ' || :err);
                END;
            END FOR;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED VALUES (:sat, NULL, NULL, NULL, 'ERROR: ' || :err);
        END;
    END FOR;

    ------------------------------------------------------------------------------------------
    -- 2. Distinct (feeder, key expression): evaluate the full expression once each
    ------------------------------------------------------------------------------------------
    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL (FEEDER_MODEL, KEY_EXPR)
    SELECT DISTINCT FEEDER_MODEL, KEY_EXPR
      FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
     WHERE NOTE IS NULL AND FEEDER_MODEL IS NOT NULL AND KEY_EXPR IS NOT NULL;

    FOR ev IN evals DO
        feeder := ev.FEEDER_MODEL;
        expr   := ev.KEY_EXPR;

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

        BEGIN
            q := 'SELECT COUNT(*) AS TOTAL_COUNT, '
              || 'COUNT_IF(NULLIF(NULLIF(TRIM(TO_VARCHAR(' || expr || ')), ''''), ''-'') IS NULL) AS NULL_COUNT '
              || 'FROM ' || db || '.INTERMEDIATE.' || feeder;
            EXECUTE IMMEDIATE :q;
            qid := SQLID;
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL e
               SET TOTAL_COUNT = r.TOTAL_COUNT, NULL_COUNT = r.NULL_COUNT,
                   SOURCE_FQN  = COALESCE(:src_tbl, :db || '.INTERMEDIATE.' || :feeder)
              FROM TABLE(RESULT_SCAN(:qid)) r
             WHERE e.FEEDER_MODEL = :feeder AND e.KEY_EXPR = :expr;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL
               SET NOTE = 'ERROR EVALUATING KEY ' || :expr || ': ' || :err,
                   SOURCE_FQN = COALESCE(:src_tbl, :db || '.INTERMEDIATE.' || :feeder)
             WHERE FEEDER_MODEL = :feeder AND KEY_EXPR = :expr;
        END;
    END FOR;

    ------------------------------------------------------------------------------------------
    -- 3. Result: 4 columns, worst first
    ------------------------------------------------------------------------------------------
    res := (
        SELECT SOURCE, TOTAL_COUNT, NULL_COUNT, NULL_PCT
          FROM (
                SELECT IFF(COUNT(*) OVER (PARTITION BY SOURCE_FQN) > 1,
                           SOURCE_FQN || ' | VIA ' || FEEDER_MODEL || ' | KEY: ' || KEY_EXPR,
                           SOURCE_FQN)
                       || IFF(NOTE IS NOT NULL, ' | ' || NOTE, '')                     AS SOURCE,
                       TOTAL_COUNT,
                       NULL_COUNT,
                       ROUND(100 * NULL_COUNT / NULLIF(TOTAL_COUNT, 0), 2)::NUMBER(6,2) AS NULL_PCT,
                       0 AS GRP
                  FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_EVAL
                UNION ALL
                SELECT DISTINCT
                       :db || '.' || IFF(STG2_MODEL IS NULL, 'TRANSACTIONAL.' || SAT_NAME, 'INTERMEDIATE.' || STG2_MODEL)
                       || ' | ' || NOTE,
                       NULL, NULL, NULL, 1
                  FROM BAGIC_PREPROD_CURATED_DB.UTILS.PKS_FEED
                 WHERE NOTE IS NOT NULL
               )
         ORDER BY GRP, NULL_PCT DESC NULLS LAST, SOURCE
    );
    RETURN TABLE(res);
END;
$$;

-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();
