/* =====================================================================================
   TEST_SP_SAT_ORPHAN_CHECK(P_SAT_NAME)
   Orphan check for a merged BGIL_DBT_V2 sat (schema TRANSACTIONAL).
     * Parent key: the sat's <ENT>_SYSTEM_HKEY -> <ENT>_HKEY.
     * Parent: HUB_<ENT> when it exists. Otherwise LNK_<ENT> (link sats, e.g. SAT_LNK_ROLE_INVESTIGATOR,
       SAT_LNK_ROLE_EMPLOYEE, SAT_AUG_LNK_ROLE_PROVIDER on PARTY_ROLE_HKEY -> LNK_PARTY_ROLE).
     * Sat -> parent: every sat key (NULL included) must be in the parent.          FAIL: orphan / NULL parent key
     * Link parent only, link -> hub: for every other *_HKEY leg of the link (e.g. PARTY_HKEY) the link row
       used by the sat must point to a row in HUB_<leg>.                              FAIL: link leg ...
       A leg with no HUB_<leg> table is reported as WARN.
     * PASS row when nothing fails. SKIPPED when the sat has neither a hub nor a link parent.
   PARENT_BK / STG2_MODEL / RECORD_SOURCE are looked up from the sat's stg2 views (unchanged logic).
   Change vs the previous version: link parent and link-leg checks added; output columns unchanged
   (HUB_NAME now holds the parent, hub or link).
   ===================================================================================== */
CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK("P_SAT_NAME" VARCHAR)
RETURNS TABLE ("SAT_NAME" VARCHAR, "HUB_NAME" VARCHAR, "PARENT_HKEY" VARCHAR, "SOURCE_SYSTEM" VARCHAR, "PARENT_BK" VARCHAR,
               "STG2_MODEL" VARCHAR, "RECORD_SOURCE" VARCHAR, "ORPHAN_KEY_HEX" VARCHAR, "SAT_ROWS" NUMBER(38,0),
               "FIRST_LOAD_DATETIME" TIMESTAMP_NTZ(9), "LAST_LOAD_DATETIME" TIMESTAMP_NTZ(9), "STATUS" VARCHAR)
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    db         VARCHAR DEFAULT 'BAGIC_PREPROD_CURATED_DB';
    sat        VARCHAR DEFAULT UPPER(SPLIT_PART(TRIM(P_SAT_NAME), '.', -1));
    sat_fqn    VARCHAR;
    hkey       VARCHAR;
    ent        VARCHAR;
    hub        VARCHAR;
    lnk        VARCHAR;
    parent     VARCHAR;
    parent_fqn VARCHAR;
    nk         VARCHAR;
    stem       VARCHAR;
    feed       VARCHAR;
    feed_ddl   VARCHAR;
    ref_name   VARCHAR;
    stg2       VARCHAR;
    i          INTEGER;
    bk_sql     VARCHAR;
    fks        VARCHAR;
    fk         VARCHAR;
    leg_hub    VARCHAR;
    leg_cnt    INTEGER;
    leg_sql    VARCHAR;
    warn_sql   VARCHAR;
    q          VARCHAR;
    res        RESULTSET;
BEGIN
    sat_fqn := db || '.TRANSACTIONAL.' || sat;

    -- parent key: <ENT>_SYSTEM_HKEY -> <ENT>_HKEY
    SELECT MAX(REPLACE(COLUMN_NAME, '_SYSTEM_HKEY', '_HKEY')) INTO :hkey
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME = :sat AND COLUMN_NAME LIKE '%SYSTEM_HKEY';
    IF (hkey IS NULL) THEN
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'ERROR: sat not found (or no *_SYSTEM_HKEY): ' || :sat_fqn);
        RETURN TABLE(res);
    END IF;
    ent := REGEXP_REPLACE(hkey, '_HKEY$', '');

    -- parent: HUB_<ENT>, else LNK_<ENT>; it must carry the same <ENT>_HKEY
    SELECT MAX(TABLE_NAME) INTO :hub
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND COLUMN_NAME = :hkey AND TABLE_NAME = 'HUB_' || :ent;
    IF (hub IS NULL) THEN
        SELECT MAX(TABLE_NAME) INTO :lnk
          FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
         WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND COLUMN_NAME = :hkey AND TABLE_NAME = 'LNK_' || :ent;
    END IF;
    parent := COALESCE(hub, lnk);
    IF (parent IS NULL) THEN
        res := (SELECT :sat, 'HUB_' || :ent || ' / LNK_' || :ent, :hkey, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::NUMBER, NULL::TIMESTAMP_NTZ, NULL::TIMESTAMP_NTZ,
                       'SKIPPED: no hub or link with ' || :hkey || ' (parent not built)');
        RETURN TABLE(res);
    END IF;
    parent_fqn := db || '.TRANSACTIONAL.' || parent;
    nk         := REGEXP_REPLACE(hkey, '_HKEY$', '_NK');
    stem       := REGEXP_REPLACE(sat, '^SAT_', '');

    -- stg2 feeds of the sat (for the PARENT_BK lookup): STITCH_/UNION_<x> -> lob sat -> STG2_<mt|mp|ot|op>__<x>
    SELECT MAX(TABLE_NAME) INTO :feed
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
     WHERE TABLE_SCHEMA = 'INTERMEDIATE'
       AND TABLE_NAME IN ('STITCH_' || :stem, 'UNION_' || :stem, 'UNION_' || REGEXP_REPLACE(:stem, '^LNK_', ''));
    IF (feed IS NOT NULL) THEN
        SELECT GET_DDL('VIEW', :db || '.INTERMEDIATE.' || :feed) INTO :feed_ddl;
        i := 1;
        LOOP
            ref_name := UPPER(REGEXP_SUBSTR(feed_ddl, 'INTERMEDIATE\\.((SAT|STG2)_[A-Z0-9_]+)', 1, i, 'ie', 1));
            IF (ref_name IS NULL) THEN BREAK; END IF;
            i := i + 1;
            IF (STARTSWITH(ref_name, 'STG2_')) THEN
                stg2 := ref_name;
            ELSE
                stg2 := 'STG2_'
                     || DECODE(REGEXP_SUBSTR(ref_name, '(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$'),
                               'MAXI_TRV', 'MT', 'MAXI_PRTNR', 'MP', 'OPUS_TRV', 'OT', 'OPUS_PRTNR', 'OP')
                     || '__'
                     || REGEXP_REPLACE(REGEXP_REPLACE(ref_name, '^SAT_', ''), '_(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$', '');
            END IF;
            -- only stg2 views that really carry <ENT>_HKEY and <ENT>_NK; each one added once.
            SELECT IFF(COUNT_IF(COLUMN_NAME IN (:hkey, :nk)) = 2
                       AND POSITION('.INTERMEDIATE.' || :stg2 || ' ' IN COALESCE(:bk_sql, '') || ' ') = 0,
                       COALESCE(:bk_sql || ' UNION ALL ', '')
                       || 'SELECT ' || :hkey || ' AS K, ' || :nk || ' AS NK, ''' || :stg2 || ''' AS STG2, '
                       || IFF(COUNT_IF(COLUMN_NAME = 'RECORD_SOURCE') = 1, 'TO_VARCHAR(RECORD_SOURCE)', 'NULL::VARCHAR')
                       || ' AS RS FROM ' || :db || '.INTERMEDIATE.' || :stg2 || ' ',
                       :bk_sql)
              INTO :bk_sql
              FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
             WHERE TABLE_SCHEMA = 'INTERMEDIATE' AND TABLE_NAME = :stg2 AND COLUMN_NAME IN (:hkey, :nk, 'RECORD_SOURCE');
        END LOOP;
    END IF;
    IF (bk_sql IS NULL) THEN
        bk_sql := 'SELECT NULL::BINARY AS K, NULL::VARCHAR AS NK, NULL::VARCHAR AS STG2, NULL::VARCHAR AS RS WHERE FALSE';
    END IF;

    -- link parent: each other *_HKEY leg of the link must resolve to its hub, for the link rows the sat uses
    leg_sql  := 'SELECT NULL::VARCHAR AS SOURCE_SYSTEM, NULL::BINARY AS K, NULL::VARCHAR AS WHY, 0 AS N, '
             || 'NULL::TIMESTAMP_NTZ AS F, NULL::TIMESTAMP_NTZ AS L WHERE FALSE';
    warn_sql := 'SELECT NULL::VARCHAR AS MSG WHERE FALSE';
    IF (lnk IS NOT NULL) THEN
        SELECT LISTAGG(COLUMN_NAME, ',') WITHIN GROUP (ORDER BY COLUMN_NAME) INTO :fks
          FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
         WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME = :lnk
           AND COLUMN_NAME LIKE '%HKEY' AND COLUMN_NAME <> :hkey;
        i := 1;
        LOOP
            fk := SPLIT_PART(COALESCE(fks, ''), ',', i);
            IF (fk IS NULL OR fk = '') THEN BREAK; END IF;
            i := i + 1;
            leg_hub := 'HUB_' || REGEXP_REPLACE(fk, '_HKEY$', '');
            SELECT COUNT(*) INTO :leg_cnt
              FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
             WHERE TABLE_SCHEMA = 'TRANSACTIONAL' AND TABLE_NAME = :leg_hub AND COLUMN_NAME = :fk;
            IF (leg_cnt = 0) THEN
                warn_sql := warn_sql || ' UNION ALL SELECT ''WARN: link leg ' || fk || ' has no table ' || leg_hub || '''';
            ELSE
                leg_sql := leg_sql || ' UNION ALL '
                        || 'SELECT s.SOURCE_SYSTEM, s.' || hkey || ' AS K, '
                        || 'IFF(l.' || fk || ' IS NULL, ''FAIL: link leg ' || fk || ' is NULL in ' || lnk || ''', '
                        || '''FAIL: link leg ' || fk || ' not in ' || leg_hub || ''') AS WHY, '
                        || 'COUNT(*) AS N, MIN(s.LOAD_DATETIME) AS F, MAX(s.LOAD_DATETIME) AS L '
                        || 'FROM ' || sat_fqn || ' s JOIN ' || parent_fqn || ' l ON l.' || hkey || ' = s.' || hkey || ' '
                        || 'WHERE NOT EXISTS (SELECT 1 FROM ' || db || '.TRANSACTIONAL.' || leg_hub || ' h '
                        || 'WHERE h.' || fk || ' = l.' || fk || ') GROUP BY 1, 2, 3';
            END IF;
        END LOOP;
    END IF;

    -- o = sat keys (incl. NULL) with no parent row; g = link rows whose leg has no hub row
    q := 'WITH o AS ( '
      || '  SELECT s.SOURCE_SYSTEM, s.' || hkey || ' AS K, COUNT(*) AS N, '
      || '         MIN(s.LOAD_DATETIME) AS F, MAX(s.LOAD_DATETIME) AS L '
      || '    FROM ' || sat_fqn || ' s '
      || '   WHERE NOT EXISTS (SELECT 1 FROM ' || parent_fqn || ' p WHERE p.' || hkey || ' = s.' || hkey || ') '
      || '   GROUP BY 1, 2), '
      || 'g AS (' || leg_sql || '), '
      || 'w AS (' || warn_sql || '), '
      || 'b AS (SELECT K, MAX(REGEXP_REPLACE(NK, ''^[^|]*\\\\|'', '''')) AS BK, '
      || '             LISTAGG(DISTINCT STG2, '', '') WITHIN GROUP (ORDER BY STG2) AS STG2, '
      || '             LISTAGG(DISTINCT RS, '', '') WITHIN GROUP (ORDER BY RS) AS RS FROM (' || bk_sql || ') '
      || '       WHERE K IN (SELECT K FROM o UNION SELECT K FROM g) GROUP BY K), '
      || 'k AS (SELECT COUNT(DISTINCT ' || hkey || ') AS KEYS FROM ' || sat_fqn || ') '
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
      || '       ''PASS: no orphans, '' || KEYS || '' distinct sat keys all in ' || parent
      || IFF(lnk IS NOT NULL, ' and every link leg in its hub', '') || ''' '
      || '  FROM k WHERE NOT EXISTS (SELECT 1 FROM o) AND NOT EXISTS (SELECT 1 FROM g) '
      || 'ORDER BY 12, 4, 10';
    res := (EXECUTE IMMEDIATE :q);
    RETURN TABLE(res);
END;
$$;

-- usage
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_investigator');   -- link parent LNK_PARTY_ROLE
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_lnk_role_employee');
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_aug_lnk_role_provider');
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_ORPHAN_CHECK('sat_claim_header');            -- hub parent, as before
