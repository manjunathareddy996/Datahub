CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_CHECK("P_SAT_NAME" VARCHAR)
RETURNS TABLE ("SAT_NAME" VARCHAR, "SOURCE_SYSTEM" VARCHAR, "LOB_SAT" VARCHAR, "STG2_MODEL" VARCHAR, "PARENT_HKEY" VARCHAR, "LOB_STITCH" VARCHAR, "FEEDER_MODEL" VARCHAR, "KEY_EXPR" VARCHAR, "FEEDER_ROWS" NUMBER(38,0), "NULL_KEY_ROWS" NUMBER(38,0), "NULL_KEY_PCT" NUMBER(5,2), "KEY_COLUMN" VARCHAR, "KEY_COLUMN_NULLS" NUMBER(38,0), "SOURCE_TABLE" VARCHAR, "SOURCE_COLUMN" VARCHAR, "VERDICT" VARCHAR)
LANGUAGE SQL
EXECUTE AS CALLER
AS '
DECLARE
    db        VARCHAR DEFAULT ''BAGIC_PREPROD_CURATED_DB'';
    sat       VARCHAR DEFAULT UPPER(TRIM(P_SAT_NAME));
    stem      VARCHAR;
    hkey      VARCHAR;
    nk        VARCHAR;
    feed      VARCHAR;
    feed_ddl  VARCHAR;
    i         INTEGER;
    k         INTEGER;
    n         INTEGER;
    ref_name  VARCHAR;
    sys       VARCHAR;
    lob_sat   VARCHAR;
    stg2      VARCHAR;
    stg2_ddl  VARCHAR;
    stg2_src  VARCHAR;
    ls_name   VARCHAR;
    ls_ddl    VARCHAR;
    expr      VARCHAR;
    feeder    VARCHAR;
    fid       INTEGER DEFAULT 0;
    tok       VARCHAR;
    cols      VARCHAR;
    q         VARCHAR;
    s_ddl     VARCHAR;
    src_tbl   VARCHAR;
    src_col   VARCHAR;
    src_feeder VARCHAR;
    err       VARCHAR;
    qid       VARCHAR;
    res       RESULTSET;
    legs    CURSOR FOR SELECT DISTINCT SOURCE_SYSTEM, LOB_SAT, STG2_MODEL FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_LEG;
    stkeys  CURSOR FOR SELECT KEY_EXPR, FEEDER_MODEL FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_STITCH_KEYS;
    fdrs    CURSOR FOR SELECT FID, FEEDER_MODEL, KEY_EXPR FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED WHERE NOTE IS NULL;
    kcols   CURSOR FOR SELECT FID, FEEDER_MODEL, KEY_COLUMN FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL;
BEGIN
    stem := REGEXP_REPLACE(sat, ''^SAT_'', '''');
 
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_LEG (
        SOURCE_SYSTEM VARCHAR, LOB_SAT VARCHAR, STG2_MODEL VARCHAR);
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_STITCH_KEYS (
        KEY_EXPR VARCHAR, FEEDER_MODEL VARCHAR);
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED (
        FID INTEGER, SOURCE_SYSTEM VARCHAR, LOB_SAT VARCHAR, STG2_MODEL VARCHAR, LOB_STITCH VARCHAR,
        FEEDER_MODEL VARCHAR, KEY_EXPR VARCHAR, FEEDER_ROWS NUMBER, NULL_KEY_ROWS NUMBER, NOTE VARCHAR);
    CREATE OR REPLACE TEMPORARY TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL (
        FID INTEGER, FEEDER_MODEL VARCHAR, KEY_COLUMN VARCHAR, KEY_COLUMN_NULLS NUMBER,
        SOURCE_TABLE VARCHAR, SOURCE_COLUMN VARCHAR);
 
    ------------------------------------------------------------------------------------------
    -- 1. Parent key of the sat: <PARENT>_SYSTEM_HKEY -> <PARENT>_HKEY -> <PARENT>_NK
    ------------------------------------------------------------------------------------------
    SELECT MAX(REPLACE(COLUMN_NAME, ''_SYSTEM_HKEY'', ''_HKEY'')) INTO :hkey
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
     WHERE TABLE_SCHEMA = ''TRANSACTIONAL'' AND TABLE_NAME = :sat AND COLUMN_NAME LIKE ''%SYSTEM_HKEY'';
    IF (hkey IS NULL) THEN
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::NUMBER, NULL::NUMBER(5,2), NULL::VARCHAR, NULL::NUMBER,
                       NULL::VARCHAR, NULL::VARCHAR, ''SAT NOT FOUND (or no *_SYSTEM_HKEY): '' || :db || ''.TRANSACTIONAL.'' || :sat);
        RETURN TABLE(res);
    END IF;
    nk := REGEXP_REPLACE(hkey, ''_HKEY$'', ''_NK'');
 
    ------------------------------------------------------------------------------------------
    -- 2. Feeds: merged STITCH_/UNION_ view -> lob sats -> stg2
    ------------------------------------------------------------------------------------------
    SELECT MAX(TABLE_NAME) INTO :feed
      FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.TABLES
     WHERE TABLE_SCHEMA = ''INTERMEDIATE''
       AND TABLE_NAME IN (''STITCH_'' || :stem, ''UNION_'' || :stem, ''UNION_'' || REGEXP_REPLACE(:stem, ''^LNK_'', ''''));
    IF (feed IS NULL) THEN
        res := (SELECT :sat, NULL::VARCHAR, NULL::VARCHAR, NULL::VARCHAR, :hkey, NULL::VARCHAR, NULL::VARCHAR,
                       NULL::VARCHAR, NULL::NUMBER, NULL::NUMBER, NULL::NUMBER(5,2), NULL::VARCHAR, NULL::NUMBER,
                       NULL::VARCHAR, NULL::VARCHAR, ''FEED VIEW NOT FOUND: INTERMEDIATE.STITCH_'' || :stem || '' / UNION_'' || :stem);
        RETURN TABLE(res);
    END IF;
 
    SELECT GET_DDL(''VIEW'', :db || ''.INTERMEDIATE.'' || :feed) INTO :feed_ddl;
    i := 1;
    LOOP
        ref_name := UPPER(REGEXP_SUBSTR(feed_ddl, ''INTERMEDIATE\\\\.((SAT|STG2)_[A-Z0-9_]+)'', 1, i, ''ie'', 1));
        IF (ref_name IS NULL) THEN BREAK; END IF;
        IF (STARTSWITH(ref_name, ''STG2_'')) THEN
            sys := IFF(STARTSWITH(ref_name, ''STG2_M''), ''MAXIMUS'', ''OPUS'');
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_LEG VALUES (:sys, NULL, :ref_name);
        ELSE
            lob_sat := ref_name;
            sys  := IFF(REGEXP_LIKE(lob_sat, ''.*_MAXI_(TRV|PRTNR)$''), ''MAXIMUS'', ''OPUS'');
            stg2 := ''STG2_''
                 || DECODE(REGEXP_SUBSTR(lob_sat, ''(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$''),
                           ''MAXI_TRV'', ''MT'', ''MAXI_PRTNR'', ''MP'', ''OPUS_TRV'', ''OT'', ''OPUS_PRTNR'', ''OP'')
                 || ''__''
                 || REGEXP_REPLACE(REGEXP_REPLACE(lob_sat, ''^SAT_'', ''''), ''_(MAXI_TRV|MAXI_PRTNR|OPUS_TRV|OPUS_PRTNR)$'', '''');
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_LEG VALUES (:sys, :lob_sat, :stg2);
        END IF;
        i := i + 1;
    END LOOP;
 
    ------------------------------------------------------------------------------------------
    -- 3. Per stg2: key expression(s) and the model each one is evaluated on
    ------------------------------------------------------------------------------------------
    FOR leg IN legs DO
        sys     := leg.SOURCE_SYSTEM;
        lob_sat := leg.LOB_SAT;
        stg2    := leg.STG2_MODEL;
        BEGIN
            SELECT GET_DDL(''VIEW'', :db || ''.INTERMEDIATE.'' || :stg2) INTO :stg2_ddl;
            -- feeder = first model the stg2 reads: stg1 (STG_), resolver (RESOLVED_), stitch (STITCH_), unpivot (UNPIVOT_ / UP_),
            -- KYC / policy stage (STAGE_), resolver (RES_). STG2_ itself is excluded.
            stg2_src := UPPER(REGEXP_SUBSTR(stg2_ddl, ''INTERMEDIATE\\\\.((STG_|RESOLVED_|STITCH_|UNPIVOT_|UP_|STAGE_|RES_)[A-Z0-9_]*)'', 1, 1, ''ie'', 1));
            IF (stg2_src IS NULL) THEN
                fid := fid + 1;
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED
                VALUES (:fid, :sys, :lob_sat, :stg2, NULL, NULL, NULL, NULL, NULL,
                        ''FEEDER MODEL NOT FOUND IN THE STG2 VIEW DDL'');
            ELSEIF (STARTSWITH(stg2_src, ''STITCH_'')) THEN
                -- b) lob stitch: one "<key expr> as parent_bk" per feeder; feeder = first "from db.schema.model" after it.
                --    Key expr = text between the last "select" and "as parent_bk" (found by reversing the chunk).
                ls_name := stg2_src;
                SELECT GET_DDL(''VIEW'', :db || ''.INTERMEDIATE.'' || :ls_name) INTO :ls_ddl;
                DELETE FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_STITCH_KEYS;
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_STITCH_KEYS
                SELECT TRIM(REVERSE(LEFT(REVERSE(chunk), POSITION(''tceles'' IN LOWER(REVERSE(chunk))) - 1))),
                       UPPER(SPLIT_PART(first_from, ''.'', -1))
                  FROM (
                        SELECT f.VALUE::VARCHAR AS chunk,
                               REGEXP_SUBSTR(LEAD(f.VALUE::VARCHAR) OVER (ORDER BY f.INDEX),
                                             ''\\\\sfrom\\\\s+([A-Za-z0-9_."]+)'', 1, 1, ''ie'', 1) AS first_from
                          FROM TABLE(FLATTEN(INPUT => SPLIT(
                               REGEXP_REPLACE(:ls_ddl, ''\\\\s+as\\\\s+parent_bk\\\\s*,'', ''~#PBK#~'', 1, 0, ''i''), ''~#PBK#~''))) f
                       )
                 WHERE first_from LIKE ''%.%.%''
                   AND POSITION(''tceles'' IN LOWER(REVERSE(chunk))) > 0;
                FOR sk IN stkeys DO
                    fid := fid + 1;
                    expr   := sk.KEY_EXPR;
                    feeder := sk.FEEDER_MODEL;
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED
                    VALUES (:fid, :sys, :lob_sat, :stg2, :ls_name, :feeder, :expr, NULL, NULL, NULL);
                END FOR;
            ELSE
                -- a) stg2 on stg1 / resolver: <PARENT>_NK = ''<HUB>|'' || (<key expr>), one line in the compiled stage
                expr := REGEXP_SUBSTR(stg2_ddl, ''[^\\\\n]*\\\\sAS\\\\s+"?'' || nk || ''"?[ ,]*\\\\n'', 1, 1, ''i'');
                expr := REGEXP_REPLACE(expr, ''\\\\s+AS\\\\s+"?'' || nk || ''"?[ ,]*\\\\n$'', '''', 1, 0, ''i'');
                expr := TRIM(REGEXP_REPLACE(expr, ''^[ \\\\t,]*''''[^'''']*''''\\\\s*\\\\|\\\\|\\\\s*'', ''''));
                fid := fid + 1;
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED
                VALUES (:fid, :sys, :lob_sat, :stg2, NULL, :stg2_src, :expr, NULL, NULL,
                        IFF(:expr IS NULL OR :expr = '''', ''KEY EXPRESSION '' || :nk || '' NOT FOUND IN STG2'', NULL));
            END IF;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            fid := fid + 1;
            INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED
            VALUES (:fid, :sys, :lob_sat, :stg2, NULL, NULL, NULL, NULL, NULL, ''ERROR: '' || :err);
        END;
    END FOR;
 
    ------------------------------------------------------------------------------------------
    -- 4. Evaluate each key on its feeder: total rows, NULL-key rows, NULL count per key column
    ------------------------------------------------------------------------------------------
    FOR fd IN fdrs DO
        fid    := fd.FID;
        feeder := fd.FEEDER_MODEL;
        expr   := fd.KEY_EXPR;
        BEGIN
            -- key columns = identifiers in the expression that are columns of the feeder
            k := 1;
            LOOP
                tok := UPPER(REGEXP_SUBSTR(REGEXP_REPLACE(expr, ''''''[^'''']*'''''', '' ''), ''[A-Za-z_][A-Za-z0-9_]*'', 1, k));
                IF (tok IS NULL) THEN BREAK; END IF;
                k := k + 1;
                SELECT COUNT(*) INTO :n
                  FROM BAGIC_PREPROD_CURATED_DB.INFORMATION_SCHEMA.COLUMNS
                 WHERE TABLE_SCHEMA = ''INTERMEDIATE'' AND TABLE_NAME = :feeder AND COLUMN_NAME = :tok;
                IF (n > 0) THEN
                    INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL
                    SELECT :fid, :feeder, :tok, NULL, NULL, NULL
                     WHERE NOT EXISTS (SELECT 1 FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL
                                        WHERE FID = :fid AND KEY_COLUMN = :tok);
                END IF;
            END LOOP;
 
            SELECT LISTAGG('''''''' || KEY_COLUMN || '''''', COUNT_IF("'' || KEY_COLUMN || ''" IS NULL)'', '', '')
              INTO :cols
              FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL WHERE FID = :fid;
 
            q := ''SELECT COUNT(*) AS TOTAL, COUNT_IF(('' || expr || '') IS NULL) AS NULL_KEYS, ''
              || ''OBJECT_CONSTRUCT('' || COALESCE(cols, '''') || '') AS COL_NULLS''
              || '' FROM '' || db || ''.INTERMEDIATE.'' || feeder;
            EXECUTE IMMEDIATE :q;
            qid := SQLID;
 
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED f
               SET FEEDER_ROWS = r.TOTAL, NULL_KEY_ROWS = r.NULL_KEYS
              FROM TABLE(RESULT_SCAN(:qid)) r
             WHERE f.FID = :fid;
 
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL kc
               SET KEY_COLUMN_NULLS = v.VALUE::NUMBER
              FROM (SELECT c.KEY, c.VALUE FROM TABLE(RESULT_SCAN(:qid)) r, LATERAL FLATTEN(INPUT => r.COL_NULLS) c) v
             WHERE kc.FID = :fid AND kc.KEY_COLUMN = v.KEY;
        EXCEPTION WHEN OTHER THEN
            err := SQLERRM;
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED SET NOTE = ''ERROR EVALUATING KEY: '' || :err WHERE FID = :fid;
        END;
    END FOR;
 
    ------------------------------------------------------------------------------------------
    -- 5. Key column -> raw source table.column (from the stg1 DDL; a resolver reads its stg1)
    ------------------------------------------------------------------------------------------
    FOR kc IN kcols DO
        fid        := kc.FID;
        src_feeder := kc.FEEDER_MODEL;
        feeder     := REGEXP_REPLACE(src_feeder, ''^RESOLVED_'', ''STG_'');
        tok    := kc.KEY_COLUMN;
        BEGIN
            SELECT GET_DDL(''VIEW'', :db || ''.INTERMEDIATE.'' || :feeder) INTO :s_ddl;
            src_col := REGEXP_SUBSTR(s_ddl, ''"([A-Za-z0-9_$#]+)"[^\\\\n]*\\\\sas\\\\s+'' || :tok || ''[ ,]*\\\\n'', 1, 1, ''ie'', 1);
            src_tbl := UPPER(REGEXP_SUBSTR(s_ddl, ''\\\\sfrom\\\\s+([A-Za-z0-9_$"]+\\\\.[A-Za-z0-9_$"]+\\\\.[A-Za-z0-9_$"]+)'', 1, 1, ''ie'', 1));
            UPDATE BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL
               SET SOURCE_TABLE = :src_tbl,
                   SOURCE_COLUMN = COALESCE(:src_col,
                                            IFF(STARTSWITH(:tok, ''W'') AND REGEXP_LIKE(:tok, ''W[0-9]+_.*''),
                                                ''(resolver walk column, joined from parent table)'', NULL),
                                            IFF(REGEXP_LIKE(:src_feeder, ''^(UP_|UNPIVOT_).*''),
                                                ''(unpivot column, built in '' || :src_feeder || '')'', NULL))
             WHERE FID = :fid AND KEY_COLUMN = :tok;
        EXCEPTION WHEN OTHER THEN
            NULL;
        END;
    END FOR;
 
    ------------------------------------------------------------------------------------------
    -- 6. Result
    ------------------------------------------------------------------------------------------
    res := (
        SELECT :sat AS SAT_NAME, f.SOURCE_SYSTEM, f.LOB_SAT, f.STG2_MODEL, :hkey AS PARENT_HKEY,
               f.LOB_STITCH, f.FEEDER_MODEL, f.KEY_EXPR,
               f.FEEDER_ROWS, f.NULL_KEY_ROWS,
               ROUND(100 * f.NULL_KEY_ROWS / NULLIF(f.FEEDER_ROWS, 0), 2)::NUMBER(5,2) AS NULL_KEY_PCT,
               k.KEY_COLUMN, k.KEY_COLUMN_NULLS, k.SOURCE_TABLE, k.SOURCE_COLUMN,
               CASE
                   WHEN f.NOTE IS NOT NULL                 THEN f.NOTE
                   WHEN f.FEEDER_ROWS = 0                  THEN ''FEEDER EMPTY: no source rows''
                   WHEN f.NULL_KEY_ROWS = 0                THEN ''OK: no NULL keys''
                   WHEN f.NULL_KEY_ROWS = f.FEEDER_ROWS    THEN ''ALL KEYS NULL: every row dropped, check the key mapping''
                   ELSE ''NULL KEYS: '' || f.NULL_KEY_ROWS || '' row(s) dropped, not loaded to hub / sat''
               END AS VERDICT
          FROM BAGIC_PREPROD_CURATED_DB.UTILS.SNC_FEED f
          LEFT JOIN BAGIC_PREPROD_CURATED_DB.UTILS.SNC_KEYCOL k ON k.FID = f.FID
         ORDER BY f.SOURCE_SYSTEM, f.STG2_MODEL, f.FEEDER_MODEL, k.KEY_COLUMN
    );
    RETURN TABLE(res);
END;
';