#!/usr/bin/env python3
"""Generate TEST_SP_SAT_PK_NULL_SUMMARY.sql from the BGIL_DBT_V2 dbt models.

Walks every merged sat (models/raw_vault/satellites) down to the source key:
  merged sat -> raw_vault feed (stitch_/union_) -> lob sats / stg2 -> stg2 <PARENT>_NK expression
  -> (lob stitch: key_expr / "... as parent_bk" per source model) -> model the key is evaluated on
  -> stg1 source('x', 'TABLE') -> fully qualified raw table.
Writes one config row per (merged sat, stg2, eval model, key expression), plus the proc that counts them.

Run from anywhere:  python3 BGIL_DBT_V2/validation/procs/gen_sat_pk_null_check.py
"""
import glob
import os
import re

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))          # BGIL_DBT_V2
MODELS = os.path.join(ROOT, 'models')
OUT = os.path.join(HERE, 'TEST_SP_SAT_PK_NULL_SUMMARY.sql')
DB = 'BAGIC_PREPROD_CURATED_DB'

# ---------------------------------------------------------------- model index
paths = {}
for f in glob.glob(os.path.join(MODELS, '**', '*.sql'), recursive=True):
    paths[os.path.splitext(os.path.basename(f))[0]] = f
text_cache = {}


def text(model):
    if model not in text_cache:
        text_cache[model] = open(paths[model]).read() if model in paths else None
    return text_cache[model]


def yaml_meta(model):
    t = text(model)
    m = t and re.search(r'\{%-?\s*set yaml_metadata\s*-?%\}(.*?)\{%-?\s*endset', t, re.S)
    if not m:
        return None
    return yaml.safe_load(re.sub(r'\{\{.*?\}\}', 'x', m.group(1)))


def refs(model):
    """ref('x') calls plus jinja source lists ({'model': 'x', ...} looped through ref(s.model)), in file order."""
    t = text(model) or ''
    found = re.findall(r"ref\(\s*'([a-z0-9_]+)'\s*\)|'model':\s*'([a-z0-9_]+)'", t)
    return list(dict.fromkeys(a or b for a, b in found))


def system_lob(model):
    p = paths.get(model, '')
    m = re.search(r'/intermediate/(maximus|opus)/(partner|travel)/', p)
    return (m.group(1).upper(), m.group(2).upper()) if m else (None, None)


# ---------------------------------------------------------------- sources -> raw table
proj = yaml.safe_load(open(os.path.join(ROOT, 'dbt_project.yml')))
pvars = proj.get('vars', {})
src_loc = {}
for y in glob.glob(os.path.join(MODELS, '**', '*.yml'), recursive=True):
    d = yaml.safe_load(open(y)) or {}
    for s in d.get('sources', []) or []:
        def res(v):
            m = re.search(r"var\('([^']+)'(?:\s*,\s*'([^']*)')?\)", str(v))
            return pvars.get(m.group(1), m.group(2)) if m else v
        src_loc[s['name']] = (res(s.get('database')), res(s.get('schema')))


def raw_table(model, seen=None):
    """First source() reached from this model (stg1 directly, resolvers / unpivots via their first ref)."""
    seen = seen or set()
    if model in seen or not text(model):
        return None
    seen.add(model)
    m = re.search(r"source\(\s*'([^']+)'\s*,\s*'([^']+)'\s*\)", text(model))
    if m:
        db, sch = src_loc.get(m.group(1), (None, None))
        return f'{db}.{sch}.{m.group(2)}'.upper()
    for r in refs(model):
        t = raw_table(r, seen)
        if t:
            return t
    return None


# ---------------------------------------------------------------- key expressions
def strip_prefix(nk):
    """'HUB_PARTY|' || (expr)  ->  expr   (literal hub prefix does not change NULL-ness, it would hide blanks)."""
    e = nk.strip()
    e = re.sub(r"^'[^']*'\s*\|\|\s*", '', e)
    if e.startswith('(') and e.endswith(')'):
        depth = 0
        for i, ch in enumerate(e):
            depth += ch == '('
            depth -= ch == ')'
            if depth == 0 and i < len(e) - 1:
                break
        else:
            e = e[1:-1].strip()
    return e


# Stitches that build parent_bk inside CTEs (no ref() right after the key), keyed by hand from the model file.
STITCH_OVERRIDES = {
    # travellers: l.policy_ref || '|MEMBERn' over the loader CTE (NULL / blank exactly when policy_ref is);
    # log_rows: policynumber over the log CTE
    'stitch_risk_person_travel_ot': [
        ('stg_ot__bjaz_trv_loader_data', 'policy_ref'),
        ('stg_ot__bjaz_trv_loader_log_table', 'policynumber'),
    ],
}


def stitch_keys(model):
    """[(eval_model, key_expr)] of a lob stitch: jinja sources list or plain SQL '<expr> as parent_bk ... from ref()'."""
    if model in STITCH_OVERRIDES:
        return STITCH_OVERRIDES[model]
    t = text(model)
    out = []
    jm = re.search(r'\{%-?\s*set sources\s*=\s*(\[.*?\])\s*-?%\}', t, re.S)
    if jm and "'key_expr'" in jm.group(1):
        for blk in re.finditer(r"'model':\s*'([a-z0-9_]+)'.*?'key_expr':\s*(\"(?:[^\"\\]|\\.)*\"|'(?:[^'\\]|\\.)*')",
                               jm.group(1), re.S):
            out.append((blk.group(1), blk.group(2)[1:-1]))
        return out
    for m in re.finditer(r'\n\s*(\S.*?)\s+as\s+parent_bk\s*,', t, re.I):
        expr = m.group(1).strip()
        if expr.lower().startswith('select'):
            expr = expr[6:].strip()
        if expr.lower() == 'parent_bk':
            continue
        fm = re.search(r"from\s+\{\{\s*ref\(\s*'([a-z0-9_]+)'\s*\)\s*\}\}", t[m.end():])
        if fm:
            out.append((fm.group(1), expr))
    return out


# ---------------------------------------------------------------- walk merged sats
rows = []   # (sat, pk, system, lob, stg2, eval_model, key_expr, raw_table, note)


def add(sat, pk, sys_, lob, stg2, ev, expr, note=None):
    if expr and '{{' in expr:
        note, expr = 'KEY EXPRESSION HAS JINJA, NOT EVALUATED', expr
    rows.append((sat, pk, sys_, lob, stg2, ev, expr, raw_table(ev) if ev else None, note))


# standard sats (raw_vault/satellites) and augmented sats (raw_vault/satellites/augmented)
for satf in sorted(glob.glob(os.path.join(MODELS, 'raw_vault', 'satellites', '**', '*.sql'), recursive=True)):
    sat = os.path.splitext(os.path.basename(satf))[0]
    meta = yaml_meta(sat) or {}
    src_pk = meta.get('src_pk') or ''
    pk = src_pk.replace('_SYSTEM_HKEY', '_HKEY')
    feed = meta.get('source_model')
    if not feed or not text(feed):
        add(sat.upper(), pk, None, None, None, None, None, f'FEED MODEL NOT FOUND: {feed}')
        continue
    stg2s = []
    for r in refs(feed):
        if r.startswith('stg2_'):
            stg2s.append(r)
        elif r.startswith('sat_'):
            lm = yaml_meta(r) or {}
            s2 = lm.get('source_model')
            stg2s.append(s2 if s2 else None) if s2 else add(sat.upper(), pk, *system_lob(r), None, None, None,
                                                           f'LOB SAT {r} HAS NO source_model')
    for s2 in dict.fromkeys(x for x in stg2s if x):
        sys_, lob = system_lob(s2)
        m2 = yaml_meta(s2)
        if not m2:
            add(sat.upper(), pk, sys_, lob, s2.upper(), None, None, 'STG2 NOT FOUND / NO YAML')
            continue
        hc = m2.get('hashed_columns') or {}
        dc = m2.get('derived_columns') or {}
        nk_col = hc.get(pk)
        if not isinstance(nk_col, str):
            add(sat.upper(), pk, sys_, lob, s2.upper(), None, None, f'{pk} NOT HASHED IN STG2')
            continue
        nk_expr = dc.get(nk_col, nk_col)           # derived NK, or a plain source column
        key = strip_prefix(str(nk_expr))
        sm = m2.get('source_model')
        if sm and sm.startswith('stitch_') and key.upper() == 'PARENT_BK':
            keys = stitch_keys(sm)
            if not keys:
                add(sat.upper(), pk, sys_, lob, s2.upper(), sm, None, f'NO KEY EXPRESSION FOUND IN {sm}')
            for ev, ex in keys:
                add(sat.upper(), pk, sys_, lob, s2.upper(), ev, ex)
        else:
            add(sat.upper(), pk, sys_, lob, s2.upper(), sm, key)

# ---------------------------------------------------------------- SQL


def q(v):
    if v is None:
        return 'NULL'
    v = str(v)
    assert '$$' not in v
    return '$$' + v + '$$'


values = ',\n'.join(
    '(' + ', '.join([str(i + 1), q(r[0]), q(r[1]), q(r[2]), q(r[3]), q(r[4] and r[4].upper()),
                     q(r[5] and f'{DB}.INTERMEDIATE.{r[5].upper()}'), q(r[6]), q(r[7]), q(r[8])]) + ')'
    for i, r in enumerate(rows))

PROC = r"""
CREATE OR REPLACE PROCEDURE BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY()
RETURNS VARCHAR
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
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
    TRUNCATE TABLE BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

    FOR r IN c1 DO
        cid  := r.CHECK_ID;
        ev   := r.EVAL_MODEL;
        expr := r.KEY_EXPR;
        BEGIN
            -- same model + expression already counted in this run: copy it
            SELECT COUNT(*) INTO :n FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
             WHERE EVAL_MODEL = :ev AND KEY_EXPR = :expr AND TOTAL_COUNT IS NOT NULL;

            IF (ev IS NULL OR expr IS NULL OR n > 0) THEN
                INSERT INTO BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
                SELECT c.LOB, c.SOURCE_SYSTEM, c.SAT_NAME, c.PK_COLUMN, c.KEY_EXPR, c.SOURCE_TABLE, c.EVAL_MODEL,
                       c.STG2_MODEL, p.TOTAL_COUNT, p.NULL_COUNT, p.NULL_PCT,
                       COALESCE(c.NOTE, IFF(p.TOTAL_COUNT IS NOT NULL, 'CACHED', NULL)),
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
"""

HEADER = f"""-- GENERATED by gen_sat_pk_null_check.py from the BGIL_DBT_V2 dbt models. Do not edit by hand: re-run the script
-- after models change.  ({len(rows)} key checks over {len(set(r[0] for r in rows))} merged sats)
--
-- PK null check for every merged satellite, written LIVE (row by row) to:
--     BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--
-- Path per row: merged sat -> feed -> lob sat -> stg2 <PARENT>_NK -> (lob stitch key_expr / parent_bk) -> EVAL_MODEL.
-- KEY_EXPR is the complete key expression (CASE ... END, coalesce, md5(...), plain column) WITHOUT the literal
-- 'HUB_X|' prefix, counted on EVAL_MODEL (the stg1 / resolver / unpivot view the key is read from, same rows as the
-- raw table). NULL_COUNT = rows where the expression is NULL, blank (empty / spaces) or '-'.
-- SOURCE_TABLE = fully qualified raw table the eval model reads (resolvers / unpivots: their driving stg1 table).
-- The same (EVAL_MODEL, KEY_EXPR) is counted once per run; repeats are copied with NOTE = 'CACHED'.
--
-- Steps: run this whole file once (creates the tables, config rows and proc), then
--     CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

CREATE OR REPLACE TABLE {DB}.UTILS.SAT_PK_CHECK_CONFIG (
    CHECK_ID      NUMBER,
    SAT_NAME      VARCHAR,
    PK_COLUMN     VARCHAR,
    SOURCE_SYSTEM VARCHAR,     -- MAXIMUS / OPUS
    LOB           VARCHAR,     -- PARTNER / TRAVEL
    STG2_MODEL    VARCHAR,
    EVAL_MODEL    VARCHAR,
    KEY_EXPR      VARCHAR,
    SOURCE_TABLE  VARCHAR,
    NOTE          VARCHAR
);

INSERT INTO {DB}.UTILS.SAT_PK_CHECK_CONFIG VALUES
{values};

CREATE OR REPLACE TABLE {DB}.UTILS.SAT_PK_NULL_CHECK (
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
"""

FOOTER = """
-- Run:
-- CALL BAGIC_PREPROD_CURATED_DB.UTILS.TEST_SP_SAT_PK_NULL_SUMMARY();

-- Live progress (another worksheet):
-- SELECT COUNT(*) AS DONE, (SELECT COUNT(*) FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_CHECK_CONFIG) AS TOTAL, MAX(CHECKED_AT)
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK;

-- Result:
-- SELECT LOB, SOURCE_SYSTEM, SAT_NAME, PK_COLUMN, KEY_EXPR, SOURCE_TABLE, TOTAL_COUNT, NULL_COUNT, NULL_PCT, NOTE
--   FROM BAGIC_PREPROD_CURATED_DB.UTILS.SAT_PK_NULL_CHECK
--  ORDER BY NULL_PCT DESC NULLS LAST, LOB, SOURCE_SYSTEM, SAT_NAME;
"""

with open(OUT, 'w') as fh:
    fh.write(HEADER + PROC + FOOTER)
print(f'{len(rows)} rows, {sum(1 for r in rows if r[8])} with notes -> {OUT}')
