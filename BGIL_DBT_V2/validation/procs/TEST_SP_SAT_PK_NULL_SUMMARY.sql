-- PK null check for every merged satellite (standard + augmented), written LIVE to:
--     BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--
-- Config: the project-wide json BGIL_DBT_V2/dbt_json_config/dbt_project_config.json (every model of the project:
-- layer, system, LOB, schema, refs, raw tables, AutomateDV metadata, stg2 keys). It is not PK-specific; this proc only
-- reads what it needs from it. Regenerate it with:  python3 BGIL_DBT_V2/dbt_json_config/gen_dbt_project_config.py
--
-- What the proc does with the config (all in SQL):
--   sat / aug_sat  -> its source_model (raw_vault STITCH_ / UNION_ feed)
--   feed refs      -> lob sats (-> their source_model = stg2) or stg2 models directly
--   stg2 keys      -> the key whose hkey = the sat's parent_hkey (src_pk without _SYSTEM)
--   key_sources    -> eval_model (view the key is read from) + complete key expression (CASE ... END, md5(...), column)
--   eval_model     -> raw_table (fully qualified source table)
-- A row counts as NULL when the key expression is NULL, blank (empty / spaces) or '-'.
--
-- PARALLEL RUN
--   * One query per eval view: a single scan of the view computes COUNT(*) and one COUNT_IF per distinct key expression
--     on that view (181 views instead of 901 checks / 362 expressions), then inserts all checks of that view at once.
--   * The per-view queries run as asynchronous child jobs (ASYNC (EXECUTE IMMEDIATE ...)), P_PARALLEL at a time
--     (default 8 = default warehouse MAX_CONCURRENCY_LEVEL); AWAIT ALL after each batch.
--   * Each job is its own small block with an exception handler: a view that fails gets NOTE = 'ERROR: ...' on all
--     its checks, the other views carry on.
--   * Live: rows arrive per view as each job finishes (watch SAT_PK_NULL_CHECK while the CALL runs).
--
-- STEPS
--   1. Models changed?  python3 BGIL_DBT_V2/dbt_json_config/gen_dbt_project_config.py
--   2. Upload dbt_project_config.json to the INTERNAL stage DBT_JSON_CONFIG (overwrite the old file):
--        Snowsight: Data > Databases > BAGIC_PREPROD_CURATED_DB > UTILS > Stages > DBT_JSON_CONFIG > + Files
--                   (leave the "path" box empty, so the file lands in the stage root)
--        SnowSQL  : PUT file:///home/shaikh-ashraf/Documents/LUMIQ_GIT/Datahub/BGIL_DBT_V2/dbt_json_config/dbt_project_config.json
--                       @BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG AUTO_COMPRESS=FALSE OVERWRITE=TRUE;
--      Check it is there:  LIST @BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG;
--   3. CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();             -- 8 views at a time
--      CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY(P_PARALLEL => 16);   -- bigger warehouse
--      Config somewhere else:  CALL ...TEST_SP_SAT_PK_NULL_SUMMARY('@<db>.<schema>.<stage>/<path>/dbt_project_config.json');
-- The objects below only need to be created once (re-run this file only when the proc itself changes).

-- ============================================================================================================
-- Shared config objects (usable by any proc / query that needs the project config)
-- ============================================================================================================
-- Internal stage for the dbt json configs (files are uploaded straight into Snowflake, no S3 involved):
CREATE STAGE IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG
    FILE_FORMAT = (TYPE = JSON)
    COMMENT = 'JSON configs of the BGIL_DBT_V2 project (dbt_project_config.json)';
-- Explicit JSON file format, used when reading the config:
CREATE FILE FORMAT IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_FF TYPE = JSON;

-- ============================================================================================================
-- PK null check: the ONLY permanent table. All work tables of the proc are TEMPORARY (TMP_PK_*), gone when the
-- session ends.
-- ============================================================================================================
CREATE TABLE IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK (
    LOB           VARCHAR,          -- PARTNER / TRAVEL
    SOURCE_SYSTEM VARCHAR,          -- MAXIMUS / OPUS
    SAT_NAME      VARCHAR,          -- merged sat in TRANSACTIONAL
    PK_COLUMN     VARCHAR,          -- parent hash key, e.g. PARTY_HKEY
    KEY_EXPR      VARCHAR,          -- full expression the PK is hashed from
    SOURCE_TABLE  VARCHAR,          -- fully qualified raw source table
    EVAL_MODEL    VARCHAR,          -- view the expression is counted on
    STG2_MODEL    VARCHAR,
    TOTAL_COUNT   NUMBER(38,0),
    NULL_COUNT    NUMBER(38,0),     -- NULL / blank / '-'
    NULL_PCT      NUMBER(6,2),
    NOTE          VARCHAR,          -- error / not-found reason
    CHECKED_AT    TIMESTAMP_NTZ
);

CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY(
    "P_CONFIG_PATH" VARCHAR DEFAULT '@BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG/dbt_project_config.json',
    "P_PARALLEL"    NUMBER  DEFAULT 8
)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    cfg       VARCHAR;
    par       INTEGER;
    q         VARCHAR;
    n         INTEGER;
    n_jobs    INTEGER DEFAULT 0;
    t0        TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP();
    jobs CURSOR FOR
        SELECT JOB_SQL FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_JOBS ORDER BY N_EXPR DESC, EVAL_MODEL;
BEGIN
    par := GREATEST(1, COALESCE(P_PARALLEL, 8));

    ------------------------------------------------------------------------------------------------------------
    -- 1. Read the project config json from the stage: one temp row per model
    ------------------------------------------------------------------------------------------------------------
    cfg := TRIM(P_CONFIG_PATH);
    IF (NOT REGEXP_LIKE(cfg, '@[A-Za-z0-9_.$/-]+\\.json')) THEN
        RETURN 'BAD CONFIG PATH: ' || cfg || ' (expected @<db>.<schema>.<stage>/<path>/<file>.json)';
    END IF;
    q := 'CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_MODELS AS '
      || 'SELECT f.VALUE:name::VARCHAR AS MODEL_NAME, f.VALUE:layer::VARCHAR AS LAYER, '
      || 'f.VALUE:system::VARCHAR AS SOURCE_SYSTEM, f.VALUE:lob::VARCHAR AS LOB, f.VALUE:fqn::VARCHAR AS FQN, '
      || 'f.VALUE:raw_table::VARCHAR AS RAW_TABLE, f.VALUE:metadata:source_model::VARCHAR AS SOURCE_MODEL, '
      || 'f.VALUE:parent_hkey::VARCHAR AS PARENT_HKEY, f.VALUE:refs AS REFS, f.VALUE:keys AS KEYS '
      || 'FROM ' || cfg || ' (FILE_FORMAT => ''BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_FF'') j, '
      || 'LATERAL FLATTEN(INPUT => j.$1:models) f';
    BEGIN
        EXECUTE IMMEDIATE :q;
    EXCEPTION WHEN OTHER THEN
        RETURN 'CANNOT READ CONFIG ' || cfg || ': ' || SQLERRM;
    END;
    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_MODELS;
    IF (n = 0) THEN
        RETURN 'NO MODELS IN ' || cfg || ': upload dbt_project_config.json to the stage';
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 2. Checks: sat -> feed -> lob sat / stg2 -> stg2 key of the sat's parent hkey -> key sources -> eval model
    ------------------------------------------------------------------------------------------------------------
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_CHECKS AS
    WITH m AS (
        SELECT * FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_MODELS
    ),
    sats AS (
        SELECT MODEL_NAME, PARENT_HKEY, SOURCE_MODEL FROM m WHERE LAYER IN ('sat', 'aug_sat')
    ),
    legs AS (
        SELECT s.MODEL_NAME AS SAT, s.PARENT_HKEY, r.INDEX AS LEG_IDX,
               IFF(rm.LAYER = 'lob_sat', rm.SOURCE_MODEL, rm.MODEL_NAME) AS STG2
          FROM sats s
          JOIN m feed ON feed.MODEL_NAME = s.SOURCE_MODEL,
               LATERAL FLATTEN(INPUT => feed.REFS) r,
               m rm
         WHERE rm.MODEL_NAME = r.VALUE::VARCHAR
           AND rm.LAYER IN ('stg2', 'lob_sat')
        QUALIFY ROW_NUMBER() OVER (PARTITION BY s.MODEL_NAME, STG2 ORDER BY r.INDEX) = 1
    ),
    keys AS (
        SELECT l.SAT, l.PARENT_HKEY, l.LEG_IDX, st.MODEL_NAME AS STG2, st.SOURCE_SYSTEM, st.LOB,
               src.INDEX AS SRC_IDX,
               src.VALUE:eval_model::VARCHAR AS EVAL_NAME,
               src.VALUE:key_expr::VARCHAR   AS KEY_EXPR,
               k.VALUE:note::VARCHAR         AS NOTE
          FROM legs l
          JOIN m st ON st.MODEL_NAME = l.STG2,
               LATERAL FLATTEN(INPUT => st.KEYS) k,
               LATERAL FLATTEN(INPUT => k.VALUE:key_sources, OUTER => TRUE) src
         WHERE k.VALUE:hkey::VARCHAR = l.PARENT_HKEY
    ),
    checks AS (
        SELECT k.SAT, k.PARENT_HKEY, k.SOURCE_SYSTEM, k.LOB, k.STG2, ev.FQN AS EVAL_MODEL, k.KEY_EXPR,
               ev.RAW_TABLE AS SOURCE_TABLE,
               COALESCE(k.NOTE, IFF(k.EVAL_NAME IS NOT NULL AND ev.MODEL_NAME IS NULL,
                                    'EVAL MODEL ' || k.EVAL_NAME || ' NOT IN CONFIG', NULL)) AS NOTE,
               k.LEG_IDX, k.SRC_IDX
          FROM keys k
          LEFT JOIN m ev ON ev.MODEL_NAME = k.EVAL_NAME
    ),
    missing AS (   -- sats the walk could not reach a key for: kept, with the reason
        SELECT s.MODEL_NAME AS SAT, s.PARENT_HKEY, NULL AS SOURCE_SYSTEM, NULL AS LOB, NULL AS STG2,
               NULL AS EVAL_MODEL, NULL AS KEY_EXPR, NULL AS SOURCE_TABLE,
               IFF(s.SOURCE_MODEL IS NULL OR NOT EXISTS (SELECT 1 FROM m WHERE m.MODEL_NAME = s.SOURCE_MODEL),
                   'FEED MODEL ' || COALESCE(s.SOURCE_MODEL, '?') || ' NOT IN CONFIG',
                   'NO STG2 KEY ' || COALESCE(s.PARENT_HKEY, '?') || ' FOUND BELOW ' || s.SOURCE_MODEL) AS NOTE,
               0 AS LEG_IDX, 0 AS SRC_IDX
          FROM sats s
         WHERE NOT EXISTS (SELECT 1 FROM checks c WHERE c.SAT = s.MODEL_NAME)
    )
    SELECT ROW_NUMBER() OVER (ORDER BY SAT, LEG_IDX, SRC_IDX) AS CHECK_ID,
           UPPER(SAT) AS SAT_NAME, PARENT_HKEY AS PK_COLUMN, SOURCE_SYSTEM, LOB, UPPER(STG2) AS STG2_MODEL,
           EVAL_MODEL, KEY_EXPR, SOURCE_TABLE, NOTE
      FROM (SELECT * FROM checks UNION ALL SELECT * FROM missing);

    ------------------------------------------------------------------------------------------------------------
    -- 3. Distinct key expressions per view (EXPR_ID = key in the view's OBJECT_CONSTRUCT of counts)
    ------------------------------------------------------------------------------------------------------------
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_EXPR AS
    SELECT EVAL_MODEL, KEY_EXPR, ROW_NUMBER() OVER (PARTITION BY EVAL_MODEL ORDER BY KEY_EXPR) AS EXPR_ID
      FROM (SELECT DISTINCT EVAL_MODEL, KEY_EXPR
              FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_CHECKS
             WHERE NOTE IS NULL AND EVAL_MODEL IS NOT NULL AND KEY_EXPR IS NOT NULL
               AND REGEXP_LIKE(EVAL_MODEL, '[A-Za-z0-9_$.]+'));

    ------------------------------------------------------------------------------------------------------------
    -- 4. One job per view: a block that scans the view once and inserts all its checks (errors -> ERROR rows)
    ------------------------------------------------------------------------------------------------------------
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_JOBS AS
    SELECT EVAL_MODEL,
           COUNT(*) AS N_EXPR,
           'DECLARE err_msg VARCHAR; BEGIN '
        || 'INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK '
        || 'SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL, c.STG2_MODEL, '
        ||        'x.T, GET(x.O, e.EXPR_ID::VARCHAR)::NUMBER, '
        ||        'ROUND(100 * GET(x.O, e.EXPR_ID::VARCHAR)::NUMBER / NULLIF(x.T, 0), 2), '
        ||        'NULL, CURRENT_TIMESTAMP()::TIMESTAMP_NTZ '
        || 'FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_CHECKS c '
        || 'JOIN BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_EXPR e ON e.EVAL_MODEL = c.EVAL_MODEL AND e.KEY_EXPR = c.KEY_EXPR '
        || 'CROSS JOIN (SELECT COUNT(*) AS T, OBJECT_CONSTRUCT('
        || LISTAGG('''' || EXPR_ID || ''', COUNT_IF(NULLIF(NULLIF(TRIM(TO_VARCHAR(' || KEY_EXPR || ')), ''''), ''-'') IS NULL)', ', ')
               WITHIN GROUP (ORDER BY EXPR_ID)
        || ') AS O FROM ' || EVAL_MODEL || ') x '
        || 'WHERE c.EVAL_MODEL = ''' || EVAL_MODEL || ''' AND c.NOTE IS NULL; '
        || 'EXCEPTION WHEN OTHER THEN '
        ||   'err_msg := SQLERRM; '
        ||   'INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK '
        ||   'SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL, c.STG2_MODEL, '
        ||          'NULL, NULL, NULL, ''ERROR: '' || :err_msg, CURRENT_TIMESTAMP()::TIMESTAMP_NTZ '
        ||   'FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_CHECKS c '
        ||   'WHERE c.EVAL_MODEL = ''' || EVAL_MODEL || ''' AND c.NOTE IS NULL AND c.KEY_EXPR IS NOT NULL; '
        || 'END;' AS JOB_SQL
      FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_EXPR
     GROUP BY EVAL_MODEL;

    ------------------------------------------------------------------------------------------------------------
    -- 5. Run: checks that cannot be counted are written straight away, then the view jobs P_PARALLEL at a time
    ------------------------------------------------------------------------------------------------------------
    TRUNCATE TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
    SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL, c.STG2_MODEL,
           NULL, NULL, NULL,
           COALESCE(c.NOTE, IFF(c.EVAL_MODEL IS NULL OR c.KEY_EXPR IS NULL, 'NO EVAL MODEL / KEY EXPRESSION',
                                'BAD EVAL MODEL NAME')),
           CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
      FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_CHECKS c
     WHERE NOT EXISTS (SELECT 1 FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_EXPR e
                        WHERE e.EVAL_MODEL = c.EVAL_MODEL AND e.KEY_EXPR = c.KEY_EXPR)
        OR c.NOTE IS NOT NULL;

    FOR j IN jobs DO
        q := j.JOB_SQL;
        ASYNC (EXECUTE IMMEDIATE :q);
        n_jobs := n_jobs + 1;
        IF (MOD(n_jobs, par) = 0) THEN
            AWAIT ALL;
        END IF;
    END FOR;
    AWAIT ALL;

    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;
    RETURN 'DONE: ' || n || ' row(s) in BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK from ' || n_jobs
        || ' view scan(s), ' || par || ' in parallel, '
        || ROUND(DATEDIFF('millisecond', t0, CURRENT_TIMESTAMP()) / 1000, 1) || ' s';
END;
$$;

-- Run:
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY(P_PARALLEL => 16);

-- Live progress (another worksheet; the TMP_PK_* tables are private to the CALL's session, so count the result table.
-- Current config: 901 checks over 181 views):
-- SELECT COUNT(*) AS CHECKS_DONE, COUNT(DISTINCT EVAL_MODEL) AS VIEWS_DONE, MAX(CHECKED_AT) AS LAST_CHECK
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

-- Result:
-- SELECT LOB, SOURCE_SYSTEM, SAT_NAME, PK_COLUMN, KEY_EXPR, SOURCE_TABLE, TOTAL_COUNT, NULL_COUNT, NULL_PCT, NOTE
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--  ORDER BY NULL_PCT DESC NULLS LAST, LOB, SOURCE_SYSTEM, SAT_NAME;

-- A view that errored (NOTE = 'ERROR: ...') fails all its checks together. To see its job text, run in the SAME
-- worksheet right after the CALL (temp tables live until the session ends):
-- SELECT JOB_SQL FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_PK_JOBS WHERE EVAL_MODEL = '<eval model>';

-- Work tables from the earlier (non-temporary) version of this proc, no longer used:
-- DROP TABLE IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG;
-- DROP TABLE IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_EXPR;
-- DROP TABLE IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_VIEW_JOB;
-- DROP VIEW  IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_MODELS;
-- DROP TABLE IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_CONFIG;
