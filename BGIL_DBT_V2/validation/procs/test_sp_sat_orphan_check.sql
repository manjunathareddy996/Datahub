/* =====================================================================================
   TEST_SP_SAT_ORPHAN_CHECK(P_SAT_NAME [, P_CONFIG_PATH])
   Orphan check for a merged BGIL_DBT_V2 sat (schema TRANSACTIONAL).

   Config: the project-wide json BGIL_DBT_V2/dbt_json_config/dbt_project_config.json, read from the internal stage
   @BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG (same stage and file format as TEST_SP_SAT_PK_NULL_SUMMARY).
   Upload / refresh it as described in TEST_SP_SAT_PK_NULL_SUMMARY.sql (steps 1 and 2).
   Everything the check needs comes from the config, nothing is guessed from object names:
     * sat            -> fqn, parent_hkey, metadata.source_model (the STITCH_ / UNION_ feed)
     * parent         -> the hub whose metadata.src_pk = parent_hkey, else the link with that src_pk
     * link legs      -> link metadata.src_fk, each to the hub whose src_pk = that fk
     * PARENT_BK      -> feed refs -> lob sats (-> their stg2) or stg2 directly -> stg2 keys entry for parent_hkey
                         (nk_column). Only stg2 views that exist and carry the hkey + nk column are used.

   Checks
     * Sat -> parent: every sat key (NULL included) must be in the parent.          FAIL: orphan / NULL parent key
     * Link parent only, link -> hub: for every leg of the link the link row used by the sat must point to a row
       in the leg's hub.                                                            FAIL: link leg ...
       A leg with no hub in the config / not built is reported as WARN.
     * PASS row when nothing fails. SKIPPED when the parent is not in the config or not built.

   Fix vs the previous version: the result query has no subquery in any WHERE clause (anti-joins and counts
   instead of NOT EXISTS / IN (SELECT ...)), which raised "Unsupported subquery type cannot be evaluated".
   Output columns unchanged (HUB_NAME holds the parent, hub or link).
   ===================================================================================== */

-- The previous version had a single argument; drop it so the 1-argument CALL is not ambiguous with the new one.
DROP PROCEDURE IF EXISTS BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK(VARCHAR);

CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK(
    "P_SAT_NAME"    VARCHAR,
    "P_CONFIG_PATH" VARCHAR DEFAULT '@BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG/dbt_project_config.json'
)
RETURNS TABLE ("SAT_NAME" VARCHAR, "HUB_NAME" VARCHAR, "PARENT_HKEY" VARCHAR, "SOURCE_SYSTEM" VARCHAR, "PARENT_BK" VARCHAR,
               "STG2_MODEL" VARCHAR, "RECORD_SOURCE" VARCHAR, "ORPHAN_KEY_HEX" VARCHAR, "SAT_ROWS" NUMBER(38,0),
               "FIRST_LOAD_DATETIME" TIMESTAMP_NTZ(9), "LAST_LOAD_DATETIME" TIMESTAMP_NTZ(9), "STATUS" VARCHAR)
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    sat        VARCHAR DEFAULT UPPER(SPLIT_PART(TRIM(P_SAT_NAME), '.', -1));   -- SAT_X, TRANSACTIONAL.SAT_X or DB.TRANSACTIONAL.SAT_X
    cfg        VARCHAR;
    sat_fqn    VARCHAR;
    hkey       VARCHAR;
    feed       VARCHAR;
    hub        VARCHAR;
    lnk        VARCHAR;
    parent     VARCHAR;
    parent_fqn VARCHAR;
    n          INTEGER;
    bk_sql     VARCHAR;
    leg_sql    VARCHAR;
    warn_sql   VARCHAR;
    q          VARCHAR;
    err        VARCHAR;
    res        RESULTSET;
BEGIN
    ------------------------------------------------------------------------------------------------------------
    -- 1. Read the project config json from the stage: one temp row per model
    ------------------------------------------------------------------------------------------------------------
    cfg := TRIM(P_CONFIG_PATH);
    IF (NOT REGEXP_LIKE(cfg, '@[A-Za-z0-9_.$/-]+\\.json')) THEN
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'ERROR: bad config path ' || :cfg || ' (expected @<db>.<schema>.<stage>/<path>/<file>.json)');
        RETURN TABLE(res);
    END IF;
    q := 'CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS AS '
      || 'SELECT f.VALUE:name::VARCHAR AS MODEL_NAME, f.VALUE:layer::VARCHAR AS LAYER, f.VALUE:fqn::VARCHAR AS FQN, '
      || 'f.VALUE:metadata:source_model::VARCHAR AS SOURCE_MODEL, f.VALUE:metadata:src_pk::VARCHAR AS SRC_PK, '
      || 'f.VALUE:metadata:src_fk AS SRC_FK, f.VALUE:parent_hkey::VARCHAR AS PARENT_HKEY, '
      || 'f.VALUE:refs AS REFS, f.VALUE:keys AS KEYS '
      || 'FROM ' || cfg || ' (FILE_FORMAT => ''BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_FF'') j, '
      || 'LATERAL FLATTEN(INPUT => j.$1:models) f';
    BEGIN
        EXECUTE IMMEDIATE :q;
    EXCEPTION WHEN OTHER THEN
        err := SQLERRM;
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'ERROR: cannot read config ' || :cfg || ': ' || :err);
        RETURN TABLE(res);
    END;

    ------------------------------------------------------------------------------------------------------------
    -- 2. The sat, its parent hkey and its feed
    ------------------------------------------------------------------------------------------------------------
    SELECT MAX(FQN), MAX(PARENT_HKEY), MAX(SOURCE_MODEL) INTO :sat_fqn, :hkey, :feed
      FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS
     WHERE LAYER IN ('sat', 'aug_sat') AND UPPER(MODEL_NAME) = :sat;
    IF (sat_fqn IS NULL OR hkey IS NULL) THEN
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'ERROR: sat not in config (or no parent_hkey): ' || :sat || ' in ' || :cfg);
        RETURN TABLE(res);
    END IF;
    SELECT COUNT(*) INTO :n
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
     WHERE TABLE_SCHEMA = SPLIT_PART(:sat_fqn, '.', 2) AND TABLE_NAME = SPLIT_PART(:sat_fqn, '.', 3);
    IF (n = 0) THEN
        res := (SELECT :sat, NULL::VARCHAR, :hkey, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'ERROR: sat table not built: ' || :sat_fqn);
        RETURN TABLE(res);
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 3. Parent: the hub with src_pk = parent_hkey, else the link with that src_pk
    ------------------------------------------------------------------------------------------------------------
    SELECT MAX(IFF(LAYER = 'hub',  FQN, NULL)), MAX(IFF(LAYER = 'link', FQN, NULL)) INTO :hub, :lnk
      FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS
     WHERE LAYER IN ('hub', 'link') AND SRC_PK = :hkey;
    IF (hub IS NOT NULL) THEN
        lnk := NULL;
    END IF;
    parent_fqn := COALESCE(hub, lnk);
    IF (parent_fqn IS NULL) THEN
        res := (SELECT :sat, NULL::VARCHAR, :hkey, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'SKIPPED: no hub or link with src_pk ' || :hkey || ' in the config');
        RETURN TABLE(res);
    END IF;
    parent := SPLIT_PART(parent_fqn, '.', 3);
    SELECT COUNT(*) INTO :n
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
     WHERE TABLE_SCHEMA = SPLIT_PART(:parent_fqn, '.', 2) AND TABLE_NAME = :parent;
    IF (n = 0) THEN
        res := (SELECT :sat, :parent, :hkey, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'SKIPPED: parent ' || :parent_fqn || ' not built');
        RETURN TABLE(res);
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 4. PARENT_BK lookup: feed refs -> lob sat (-> its stg2) or stg2 -> stg2 keys entry for the parent hkey.
    --    Only stg2 views that exist and carry the hkey and the nk column are used.
    ------------------------------------------------------------------------------------------------------------
    SELECT LISTAGG('SELECT ' || :hkey || ' AS K, ' || x.NK_COL || ' AS NK, ''' || x.STG2_UP || ''' AS STG2, '
                   || IFF(x.HAS_RS > 0, 'TO_VARCHAR(RECORD_SOURCE)', 'NULL::VARCHAR') || ' AS RS FROM ' || x.FQN,
                   ' UNION ALL ') WITHIN GROUP (ORDER BY x.STG2_UP)
      INTO :bk_sql
      FROM (SELECT DISTINCT st.FQN, UPPER(st.MODEL_NAME) AS STG2_UP, k.VALUE:nk_column::VARCHAR AS NK_COL,
                   c.HAS_RS
              FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS fd,
                   LATERAL FLATTEN(INPUT => fd.REFS) r,
                   BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS rm,
                   BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS st,
                   LATERAL FLATTEN(INPUT => st.KEYS) k,
                   (SELECT TABLE_NAME, COUNT_IF(COLUMN_NAME = 'RECORD_SOURCE') AS HAS_RS, ARRAY_AGG(COLUMN_NAME) AS COLS
                      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
                     WHERE TABLE_SCHEMA = 'INTERMEDIATE' AND STARTSWITH(TABLE_NAME, 'STG2_')
                     GROUP BY TABLE_NAME) c
             WHERE fd.MODEL_NAME = :feed
               AND rm.MODEL_NAME = r.VALUE::VARCHAR
               AND rm.LAYER IN ('stg2', 'lob_sat')
               AND st.MODEL_NAME = IFF(rm.LAYER = 'lob_sat', rm.SOURCE_MODEL, rm.MODEL_NAME)
               AND k.VALUE:hkey::VARCHAR = :hkey
               AND c.TABLE_NAME = UPPER(st.MODEL_NAME)
               AND ARRAY_CONTAINS(:hkey::VARIANT, c.COLS)
               AND ARRAY_CONTAINS(k.VALUE:nk_column, c.COLS)) x;
    IF (bk_sql IS NULL OR bk_sql = '') THEN
        bk_sql := 'SELECT NULL::BINARY AS K, NULL::VARCHAR AS NK, NULL::VARCHAR AS STG2, NULL::VARCHAR AS RS WHERE FALSE';
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 5. Link parent only: every leg (src_fk) must resolve to its hub, for the link rows the sat uses
    ------------------------------------------------------------------------------------------------------------
    leg_sql  := 'SELECT NULL::VARCHAR AS SOURCE_SYSTEM, NULL::BINARY AS K, NULL::VARCHAR AS WHY, 0 AS N, '
             || 'NULL::TIMESTAMP_NTZ AS F, NULL::TIMESTAMP_NTZ AS L WHERE FALSE';
    warn_sql := 'SELECT NULL::VARCHAR AS MSG WHERE FALSE';
    IF (lnk IS NOT NULL) THEN
        SELECT LISTAGG(IFF(x.HUB_FQN IS NULL OR t.TABLE_NAME IS NULL, NULL,
                   ' UNION ALL SELECT s.SOURCE_SYSTEM, s.' || :hkey || ' AS K, '
                || 'IFF(l.' || x.FK || ' IS NULL, ''FAIL: link leg ' || x.FK || ' is NULL in ' || :parent || ''', '
                || '''FAIL: link leg ' || x.FK || ' not in ' || SPLIT_PART(x.HUB_FQN, '.', 3) || ''') AS WHY, '
                || 'COUNT(*) AS N, MIN(s.LOAD_DATETIME) AS F, MAX(s.LOAD_DATETIME) AS L '
                || 'FROM ' || :sat_fqn || ' s '
                || 'JOIN ' || :parent_fqn || ' l ON l.' || :hkey || ' = s.' || :hkey || ' '
                || 'LEFT JOIN (SELECT DISTINCT ' || x.FK || ' AS K FROM ' || x.HUB_FQN || ') h ON h.K = l.' || x.FK || ' '
                || 'WHERE h.K IS NULL GROUP BY 1, 2, 3'), '') WITHIN GROUP (ORDER BY x.FK),
               LISTAGG(IFF(x.HUB_FQN IS NULL OR t.TABLE_NAME IS NULL,
                   ' UNION ALL SELECT ''WARN: link leg ' || x.FK || ' has no hub '
                || IFF(x.HUB_FQN IS NULL, 'in the config', SPLIT_PART(x.HUB_FQN, '.', 3) || ' (not built)') || '''',
                   NULL), '') WITHIN GROUP (ORDER BY x.FK)
          INTO :leg_sql, :warn_sql
          FROM (SELECT lf.FK, MAX(h.FQN) AS HUB_FQN
                  FROM (SELECT f.VALUE::VARCHAR AS FK
                          FROM BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS l,
                               LATERAL FLATTEN(INPUT => l.SRC_FK) f
                         WHERE l.FQN = :lnk) lf
                  LEFT JOIN BAGIC_PREPROD_CURATED_DB.UTILS.TMP_ORPH_MODELS h
                    ON h.LAYER = 'hub' AND h.SRC_PK = lf.FK
                 GROUP BY lf.FK) x
          LEFT JOIN BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES t
            ON t.TABLE_SCHEMA = SPLIT_PART(x.HUB_FQN, '.', 2) AND t.TABLE_NAME = SPLIT_PART(x.HUB_FQN, '.', 3);
        leg_sql  := 'SELECT NULL::VARCHAR AS SOURCE_SYSTEM, NULL::BINARY AS K, NULL::VARCHAR AS WHY, 0 AS N, '
                 || 'NULL::TIMESTAMP_NTZ AS F, NULL::TIMESTAMP_NTZ AS L WHERE FALSE' || COALESCE(leg_sql, '');
        warn_sql := 'SELECT NULL::VARCHAR AS MSG WHERE FALSE' || COALESCE(warn_sql, '');
    END IF;

    ------------------------------------------------------------------------------------------------------------
    -- 6. Result. p = parent keys; o = sat keys (incl. NULL) with no parent row; g = link rows whose leg has no hub row.
    --    No subquery in any WHERE clause: anti-joins (LEFT JOIN ... IS NULL) and a count for the PASS row.
    ------------------------------------------------------------------------------------------------------------
    q := 'WITH p AS (SELECT DISTINCT ' || hkey || ' AS K FROM ' || parent_fqn || '), '
      || 'o AS ( '
      || '  SELECT s.SOURCE_SYSTEM, s.' || hkey || ' AS K, COUNT(*) AS N, '
      || '         MIN(s.LOAD_DATETIME) AS F, MAX(s.LOAD_DATETIME) AS L '
      || '    FROM ' || sat_fqn || ' s LEFT JOIN p ON p.K = s.' || hkey || ' '
      || '   WHERE p.K IS NULL '
      || '   GROUP BY 1, 2), '
      || 'g AS (' || leg_sql || '), '
      || 'w AS (' || warn_sql || '), '
      || 'bad AS (SELECT K FROM o UNION SELECT K FROM g), '
      || 'b AS (SELECT x.K, MAX(REGEXP_REPLACE(x.NK, ''^[^|]*\\\\|'', '''')) AS BK, '
      || '             LISTAGG(DISTINCT x.STG2, '', '') WITHIN GROUP (ORDER BY x.STG2) AS STG2, '
      || '             LISTAGG(DISTINCT x.RS, '', '') WITHIN GROUP (ORDER BY x.RS) AS RS '
      || '        FROM (' || bk_sql || ') x JOIN bad ON bad.K = x.K GROUP BY x.K), '
      || 'k AS (SELECT COUNT(DISTINCT ' || hkey || ') AS KEYS FROM ' || sat_fqn || '), '
      || 'nb AS (SELECT COUNT(*) AS BAD_N FROM bad) '
      || 'SELECT ''' || sat || ''', ''' || parent || ''', ''' || hkey || ''', o.SOURCE_SYSTEM, b.BK, b.STG2, b.RS, '
      || '       COALESCE(HEX_ENCODE(o.K), ''<NULL KEY>''), o.N, o.F::TIMESTAMP_NTZ, o.L::TIMESTAMP_NTZ, '
      || '       IFF(o.K IS NULL, ''FAIL: NULL parent key'', ''FAIL: orphan, key not in ' || parent || ''') '
      || '  FROM o LEFT JOIN b ON b.K = o.K '
      || 'UNION ALL '
      || 'SELECT ''' || sat || ''', ''' || parent || ''', ''' || hkey || ''', g.SOURCE_SYSTEM, b.BK, b.STG2, b.RS, '
      || '       HEX_ENCODE(g.K), g.N, g.F::TIMESTAMP_NTZ, g.L::TIMESTAMP_NTZ, g.WHY '
      || '  FROM g LEFT JOIN b ON b.K = g.K '
      || 'UNION ALL '
      || 'SELECT ''' || sat || ''', ''' || parent || ''', ''' || hkey || ''', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, w.MSG '
      || '  FROM w '
      || 'UNION ALL '
      || 'SELECT ''' || sat || ''', ''' || parent || ''', ''' || hkey || ''', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '
      || '       ''PASS: no orphans, '' || k.KEYS || '' distinct sat keys all in ' || parent
      || IFF(lnk IS NOT NULL, ' and every link leg in its hub', '') || ''' '
      || '  FROM k CROSS JOIN nb WHERE nb.BAD_N = 0 '
      || 'ORDER BY 12, 4, 10';
    res := (EXECUTE IMMEDIATE :q);
    RETURN TABLE(res);
END;
$$;

-- usage (config uploaded to @BAGIC_PREPROD_CURATED_DB.UTILS.DBT_JSON_CONFIG, see TEST_SP_SAT_PK_NULL_SUMMARY.sql)
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_header');            -- hub parent
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_investigator');   -- link parent LNK_PARTY_ROLE
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_lnk_role_provider');
-- Config somewhere else:
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_header', '@<db>.<schema>.<stage>/<path>/dbt_project_config.json');
