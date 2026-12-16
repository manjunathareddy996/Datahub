-- PK null check for every merged satellite (standard + augmented), written LIVE (row by row) to:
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
-- Each check counts, on the eval model, rows where the key expression is NULL, blank (empty / spaces) or '-'.
-- The same (eval model, key expression) is counted once per run; repeats copy the numbers with NOTE = 'CACHED'.
--
-- STEPS
--   1. Models changed?  python3 BGIL_DBT_V2/dbt_json_config/gen_dbt_project_config.py
--   2. Upload dbt_project_config.json to the stage DBT_JSON_CONFIG (overwrite the old file):
--        Snowsight: Data > Databases > BAGIC_PREPROD_CURATED_DB > UTILS > Stages > DBT_JSON_CONFIG > + Files
--        SnowSQL  : PUT file:///home/shaikh-ashraf/Documents/LUMIQ_GIT/Datahub/BGIL_DBT_V2/dbt_json_config/dbt_project_config.json
--                       @BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG AUTO_COMPRESS=FALSE OVERWRITE=TRUE;
--   3. CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();
--      Config somewhere else:  CALL ...TEST_SP_SAT_PK_NULL_SUMMARY('@<db>.<schema>.<stage>/<path>/dbt_project_config.json');
-- The objects below only need to be created once (re-run this file only when the proc itself changes).

-- ============================================================================================================
-- Shared config objects (usable by any proc / query that needs the project config)
-- ============================================================================================================
-- Stage for the dbt json configs. Internal stage by default (no S3 setup needed):
CREATE STAGE IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG
    FILE_FORMAT = (TYPE = JSON)
    COMMENT = 'JSON configs of the BGIL_DBT_V2 project (dbt_project_config.json)';
-- S3 instead, same pattern as S3_MASTER_JSON_STG. Take URL and STORAGE_INTEGRATION from
-- DESCRIBE STAGE BAGIC_PREPROD_CURATED_DB.UTILS.S3_MASTER_JSON_STG; / SHOW STORAGE INTEGRATIONS; (the procs do not change):
-- CREATE OR REPLACE STAGE BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG
--     URL = 's3://<bucket>/<path>/dbt_json_config/'
--     STORAGE_INTEGRATION = <integration used by S3_MASTER_JSON_STG>
--     FILE_FORMAT = (TYPE = JSON);
CREATE FILE FORMAT IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_FF TYPE = JSON;

-- Last loaded project config (whole json in one row)
CREATE TABLE IF NOT EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_CONFIG (
    CONFIG       VARIANT,
    CONFIG_PATH  VARCHAR,
    LOADED_AT    TIMESTAMP_NTZ
);

-- One row per model of the project, e.g.  SELECT * FROM UTILS.DBT_PROJECT_MODELS WHERE LAYER = 'stg2';
CREATE OR REPLACE VIEW BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_MODELS AS
SELECT f.VALUE:name::VARCHAR                  AS MODEL_NAME,
       f.VALUE:layer::VARCHAR                 AS LAYER,
       f.VALUE:system::VARCHAR                AS SOURCE_SYSTEM,
       f.VALUE:lob::VARCHAR                   AS LOB,
       f.VALUE:fqn::VARCHAR                   AS FQN,
       f.VALUE:schema::VARCHAR                AS SCHEMA_NAME,
       f.VALUE:materialized::VARCHAR          AS MATERIALIZED,
       f.VALUE:raw_table::VARCHAR             AS RAW_TABLE,
       f.VALUE:metadata:source_model::VARCHAR AS SOURCE_MODEL,
       f.VALUE:parent_hkey::VARCHAR           AS PARENT_HKEY,
       f.VALUE:refs                           AS REFS,
       f.VALUE:keys                           AS KEYS,
       f.VALUE:key_sources                    AS KEY_SOURCES,
       f.VALUE:metadata                       AS METADATA,
       f.VALUE:path::VARCHAR                  AS PATH,
       f.VALUE                                AS MODEL
  FROM BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_CONFIG c,
       LATERAL FLATTEN(INPUT => c.CONFIG:models) f;

-- ============================================================================================================
-- PK null check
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
    NOTE          VARCHAR,          -- error / not-found reason, or CACHED
    CHECKED_AT    TIMESTAMP_NTZ
);

CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY(
    "P_CONFIG_PATH" VARCHAR DEFAULT '@BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG/dbt_project_config.json'
)
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    cfg     VARCHAR;
    cid     INTEGER;
    expr    VARCHAR;
    ev      VARCHAR;
    q       VARCHAR;
    qid     VARCHAR;
    n       INTEGER;
    err     VARCHAR;
    c1 CURSOR FOR
        SELECT CHECK_ID, EVAL_MODEL, KEY_EXPR
          FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG
         ORDER BY CHECK_ID;
BEGIN
    ------------------------------------------------------------------------------------------------------------
    -- 1. Load the project config json from the stage into UTILS.DBT_PROJECT_CONFIG
    ------------------------------------------------------------------------------------------------------------
    cfg := TRIM(P_CONFIG_PATH);
    IF (NOT REGEXP_LIKE(cfg, '@[A-Za-z0-9_.$/-]+\\.json')) THEN
        RETURN 'BAD CONFIG PATH: ' || cfg || ' (expected @<db>.<schema>.<stage>/<path>/<file>.json)';
    END IF;
    q := 'INSERT OVERWRITE INTO BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_CONFIG '
      || 'SELECT $1, ''' || cfg || ''', CURRENT_TIMESTAMP()::TIMESTAMP_NTZ '
      || 'FROM ' || cfg || ' (FILE_FORMAT => ''BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_FF'')';
    BEGIN
        EXECUTE IMMEDIATE :q;
    EXCEPTION WHEN OTHER THEN
        RETURN 'CANNOT READ CONFIG ' || cfg || ': ' || SQLERRM;
    END;
    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_MODELS;
    IF (n = 0) THEN
        RETURN 'NO MODELS IN ' || cfg || ': upload dbt_project_config.json to the stage';
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 2. Sat -> feed -> lob sat / stg2 -> stg2 key of the sat's parent hkey -> key sources -> eval model
    ------------------------------------------------------------------------------------------------------------
    CREATE OR REPLACE TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG AS
    WITH m AS (
        SELECT * FROM BAGIC_PREPROD_CURATED_DB.UTILS.DBT_PROJECT_MODELS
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
    -- 3. Count each check and write it right away
    ------------------------------------------------------------------------------------------------------------
    TRUNCATE TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

    FOR r IN c1 DO
        cid  := r.CHECK_ID;
        ev   := r.EVAL_MODEL;
        expr := r.KEY_EXPR;
        BEGIN
            -- same view + expression already counted in this run: copy it
            SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
             WHERE EVAL_MODEL = :ev AND KEY_EXPR = :expr AND TOTAL_COUNT IS NOT NULL;

            IF (ev IS NULL OR expr IS NULL OR n > 0) THEN
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL,
                       c.STG2_MODEL, p.TOTAL_COUNT, p.NULL_COUNT, p.NULL_PCT,
                       COALESCE(c.NOTE, IFF(p.TOTAL_COUNT IS NOT NULL, 'CACHED', 'NO EVAL MODEL / KEY EXPRESSION')),
                       CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
                  FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG c
                  LEFT JOIN (SELECT TOTAL_COUNT, NULL_COUNT, NULL_PCT
                               FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                              WHERE EVAL_MODEL = :ev AND KEY_EXPR = :expr AND TOTAL_COUNT IS NOT NULL
                              LIMIT 1) p ON TRUE
                 WHERE c.CHECK_ID = :cid;
            ELSE
                q := 'SELECT COUNT(*) AS T, COUNT_IF(NULLIF(NULLIF(TRIM(TO_VARCHAR(' || expr || ')), ''''), ''-'') IS NULL) AS N '
                  || 'FROM ' || ev;
                EXECUTE IMMEDIATE :q;
                qid := SQLID;
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL,
                       c.STG2_MODEL, x.T, x.N, ROUND(100 * x.N / NULLIF(x.T, 0), 2), NULL,
                       CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
                  FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG c, TABLE(RESULT_SCAN(:qid)) x
                 WHERE c.CHECK_ID = :cid;
            END IF;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
            SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL,
                   c.STG2_MODEL, NULL, NULL, NULL, 'ERROR: ' || :err, CURRENT_TIMESTAMP()::TIMESTAMP_NTZ
              FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG c
             WHERE c.CHECK_ID = :cid;
        END;
    END FOR;

    SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;
    RETURN 'DONE: ' || n || ' row(s) in BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK';
END;
$$;

-- Run:
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

-- Live progress (another worksheet):
-- SELECT COUNT(*) AS DONE, (SELECT COUNT(*) FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG) AS TOTAL, MAX(CHECKED_AT)
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

-- Result:
-- SELECT LOB, SOURCE_SYSTEM, SAT_NAME, PK_COLUMN, KEY_EXPR, SOURCE_TABLE, TOTAL_COUNT, NULL_COUNT, NULL_PCT, NOTE
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--  ORDER BY NULL_PCT DESC NULLS LAST, LOB, SOURCE_SYSTEM, SAT_NAME;
