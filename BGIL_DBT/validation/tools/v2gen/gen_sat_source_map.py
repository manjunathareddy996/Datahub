"""Build BGIL_DBT/validation/sat_source_map.sql : sat column -> source model / expression / raw table & column.

The map is read by TEST_SAT_SOURCE_NULL_CHECK (validation/sat_source_null_check.sql). One row per
(merged sat, LOB, sat column, source feed). Re-run after any model change:
    python3 BGIL_DBT/validation/tools/v2gen/gen_sat_source_map.py
"""
import collections
import glob
import os
import re
import sys

import openpyxl
import yaml

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen  # noqa: E402

ROOT = gen.ROOT
M = gen.V2
VAL = f'{ROOT}/BGIL_DBT/validation'
OUT = f'{VAL}/test_sat_validation.sql'
TEMPLATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'test_sat_validation.template.sql')
LOBTAG = {('Partner', 'OPUS'): 'op', ('Travel', 'OPUS'): 'ot', ('Partner', 'MAXIMUS'): 'mp', ('Travel', 'MAXIMUS'): 'mt'}
LOBTXT = {'op': 'OPUS_PARTNER', 'ot': 'OPUS_TRAVEL', 'mp': 'MAXIMUS_PARTNER', 'mt': 'MAXIMUS_TRAVEL'}
SYSTXT = {'op': 'OPUS', 'ot': 'OPUS', 'mp': 'MAXIMUS', 'mt': 'MAXIMUS'}
NAME2TAG = {'OPUS PARTNER': 'op', 'OPUS TRAVEL': 'ot', 'MAXIMUS PARTNER': 'mp', 'MAXIMUS TRAVEL': 'mt'}

# ---------------------------------------------------------------- raw locations (dbt vars + source yml)
proj = yaml.safe_load(open(f'{ROOT}/BGIL_DBT_V2/dbt_project.yml'))
VARS = proj.get('vars', {})


def var_default(expr):
    m = re.search(r"var\('([^']+)'(?:\s*,\s*'([^']*)')?\)", str(expr))
    if not m:
        return str(expr).strip(' "')
    return VARS.get(m.group(1), m.group(2) or m.group(1))


SOURCES = {}
for yml in glob.glob(f'{M}/intermediate/**/*sources*.yml', recursive=True):
    for s in (yaml.safe_load(open(yml)) or {}).get('sources', []):
        SOURCES[s['name']] = (var_default(s.get('database', '')), var_default(s.get('schema', '')))

_model_text = {}
_alias = {}


def model_text(name):
    if name not in _model_text:
        hits = glob.glob(f'{M}/**/{name}.sql', recursive=True)
        _model_text[name] = open(hits[0]).read() if hits else ''
    return _model_text[name]


def raw_info(model):
    """(raw_db, raw_schema, raw_table, {alias: raw column}) for a plain stg_ model that reads source() directly."""
    t = model_text(model)
    m = re.search(r"source\('([^']+)',\s*'([^']+)'\)", t)
    if not m or m.group(1) not in SOURCES:
        return None
    if model not in _alias:
        a = {}
        for line in t.split('\n'):
            mm = re.match(r'^\s*(.*?)\s+as\s+(\w+),?\s*$', line)
            if mm:
                q = re.search(r'"([^"]+)"', mm.group(1))
                if q:
                    a[mm.group(2).lower()] = q.group(1)
        _alias[model] = a
    db, sch = SOURCES[m.group(1)]
    return db, sch, m.group(2), _alias[model]


# ---------------------------------------------------------------- merge map (same rules as run_aug.py)
wb = openpyxl.load_workbook(f'{VAL}/Partner_Travel_Sat_Combine_Candidates.xlsx', read_only=True)
rows_cc = list(wb['Combine_Candidates'].iter_rows(values_only=True))
hdr = rows_cc[0]
merge = {}
for r in rows_cc[1:]:
    d = dict(zip(hdr, r))
    if d['Rating'] in ('High', 'Medium', 'Low'):
        merge[(d['Standard sat'], LOBTAG[(d['Domain'], d['Build'])])] = d['Augmented sat']
ws = openpyxl.load_workbook(f'{VAL}/SAT_ANALYSIS_ALL_LOBS.xlsx', read_only=True)['SAT_ANALYSIS']
yes = collections.defaultdict(set)
for r in list(ws.iter_rows(values_only=True))[1:]:
    if r[3] == 'YES' and r[2] in NAME2TAG:
        yes[r[1]].add(NAME2TAG[r[2]])
merged_lobs = collections.defaultdict(set)
for (std, lob), aug in merge.items():
    merged_lobs[aug].add(lob)


def check_expr(c):
    k = c.get('kind', 'plain')
    if k == 'vobj':
        parts = gen.split_top(c['args'])
        vals = [p.strip() for p in parts[1::2]]
        return 'COALESCE(' + ', '.join(f"NULLIF(TRIM(TO_VARCHAR({v})), '')" for v in vals) + ')'
    if k == 'vraw':
        return c['expr']
    return f"NULLIF(TRIM(TO_VARCHAR({c['expr']})), '')"


def rows_for(sat, lobs, aug_by_lob):
    out = []
    for lob in lobs:
        sp = gen.get_sp(lob, sat, (aug_by_lob or {}).get(lob))
        if not sp or not sp['sources']:
            continue
        for s in sp['sources']:
            ri = raw_info(s['model'])
            for c in s['cols']:
                rawcol = None
                if ri and c.get('kind', 'plain') in ('plain', 'vscalar') and re.fullmatch(r'\w+', c['expr'].strip()):
                    rawcol = ri[3].get(c['expr'].strip().lower())
                out.append(dict(
                    sat=sat.upper(), lob=LOBTXT[lob], system=SYSTXT[lob], col=c['tgt'].upper(), model=s['model'],
                    expr=check_expr(c), kind=c.get('kind', 'plain'), tag=s['tag'],
                    raw_db=ri[0] if ri else None, raw_schema=ri[1] if ri else None, raw_table=ri[2] if ri else None,
                    raw_col=rawcol))
    return out


std_sats = sorted(os.path.basename(p)[:-4] for p in glob.glob(f'{M}/raw_vault/satellites/*.sql'))
aug_sats = sorted(os.path.basename(p)[:-4] for p in glob.glob(f'{M}/raw_vault/satellites/augmented/*.sql'))


def build_rows():
    allrows = []
    for std in std_sats:
        abl = {lob: aug for (s, lob), aug in merge.items() if s == std}
        allrows += rows_for(std, ['op', 'ot', 'mp', 'mt'], abl)
    for aug in aug_sats:
        left = [l for l in ['op', 'ot', 'mp', 'mt'] if l in (yes[aug] - merged_lobs.get(aug, set()))]
        allrows += rows_for(aug, left, None)

    # de-duplicate (a column read twice from one model with the same expression)
    seen, rows = set(), []
    for r in allrows:
        k = (r['sat'], r['lob'], r['col'], r['model'], r['expr'])
        if k not in seen:
            seen.add(k)
            rows.append(r)
    return rows


def main():
    rows = build_rows()
    D = '\u00a4'   # field delimiter inside the embedded text (checked: never occurs in the data)
    LOBCODE = {'OPUS_PARTNER': 'op', 'OPUS_TRAVEL': 'ot', 'MAXIMUS_PARTNER': 'mp', 'MAXIMUS_TRAVEL': 'mt'}
    models = {}
    for r in rows:
        models.setdefault(r['model'], '.'.join(x for x in (r['raw_db'], r['raw_schema'], r['raw_table']) if x))
    mid = {m: f'm{i}' for i, m in enumerate(models)}
    lines = []
    for r in rows:
        if r['kind'] in ('plain', 'vscalar'):
            m = re.fullmatch(r"NULLIF\(TRIM\(TO_VARCHAR\((.*)\)\), ''\)", r['expr'], re.S)
            e = m.group(1) if m else r['expr']   # the procedure re-applies NULLIF(TRIM(TO_VARCHAR(..)),'') for plain / vscalar
            assert m, r['expr']
        else:
            e = r['expr']                          # vobj / vraw: full check expression
        f = [r['sat'], LOBCODE[r['lob']], mid[r['model']], r['col'], e, r['kind'], r['raw_col'] or '']
        assert not any(D in x or '\n' in x or '\\' in x for x in f), f
        lines.append(D.join(f))
    mlines = [D.join([mid[m], m, fq]) for m, fq in models.items()]
    esc = lambda s: s.replace("'", "''")
    text = open(TEMPLATE).read()
    text = (text.replace('__MAP_ROWS__', esc('\n'.join(lines))).replace('__MODEL_ROWS__', esc('\n'.join(mlines)))
            .replace('__ROWS__', str(len(rows))).replace('__SATS__', str(len({r['sat'] for r in rows}))).replace('__MODELS__', str(len(models))))
    open(OUT, 'w').write(text)
    print('rows', len(rows), '| sats', len({r['sat'] for r in rows}), '| models', len(models), '| with raw column', sum(1 for r in rows if r['raw_col']),
          '| file KB', round(len(text.encode()) / 1024), '| written', OUT)


if __name__ == '__main__':
    main()
