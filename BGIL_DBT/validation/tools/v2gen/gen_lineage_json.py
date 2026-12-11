"""Build BGIL_DBT/validation/sat_lineage.json : complete column mapping from staging (stg1) to the TRANSACTIONAL sats.

For every merged sat (raw_vault/satellites and satellites/augmented) and every payload / multi-active key column:
    merged sat <- merged stitch / union feed <- LOB sat <- stg2 <- LOB stitch <- staging feeds (stg1 / resolved / unpivot) <- raw column
The chain is read from the ACTUAL model files (source_model / ref edges, payload lists, derived columns, stitch outputs), then each column is
checked for presence in every layer, so a column dropped in one layer shows up under "issues". Source expressions and raw columns come from the
lineage code of gen_sat_source_map.py.  The model graph ("models") is what dbt's manifest.json would give (ref + AutomateDV source_model edges).

    python3 BGIL_DBT/validation/tools/v2gen/gen_lineage_json.py [--manifest path/to/manifest.json]

--manifest   optional dbt manifest (from `dbt parse`): its model-to-model edges are compared with the ones read from the files.
"""
import ast
import collections
import datetime
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen  # noqa: E402
import gen_sat_source_map as sm  # noqa: E402

ROOT = gen.ROOT
M = gen.V2
OUT = os.environ.get('LINEAGE_OUT', f'{ROOT}/BGIL_DBT/validation/sat_lineage.json')
LOBNAME = {'op': 'OPUS_PARTNER', 'ot': 'OPUS_TRAVEL', 'mp': 'MAXIMUS_PARTNER', 'mt': 'MAXIMUS_TRAVEL'}
SFX = {'opus_prtnr': 'op', 'opus_trv': 'ot', 'maxi_prtnr': 'mp', 'maxi_trv': 'mt'}
LOBTAG = {'op': 'opus_prtnr', 'ot': 'opus_trv', 'mp': 'maxi_prtnr', 'mt': 'maxi_trv'}
SYS = {'opus': ('op', 'ot'), 'maximus': ('mp', 'mt')}

# ------------------------------------------------------------------ model index and graph (the manifest equivalent)
paths = {}
for p in glob.glob(f'{M}/**/*.sql', recursive=True):
    paths[os.path.basename(p)[:-4]] = p
text_of = {n: open(p).read() for n, p in paths.items()}


def layer_of(path):
    r = os.path.relpath(path, M).split(os.sep)
    if r[0] == 'intermediate':
        sub = r[3]
        return {'staging': 'stg1', 'stage_2': 'stg2', 'stitch': 'lob_stitch', 'lob_sats': 'lob_sat'}[sub], 'INTERMEDIATE'
    sub = r[1]
    if sub == 'hubs':
        return 'hub', 'TRANSACTIONAL'
    if sub == 'links':
        return 'link', 'TRANSACTIONAL'
    if sub == 'stitch':
        return 'vault_stitch', 'INTERMEDIATE'
    return ('aug_sat' if r[2:3] == ['augmented'] else 'sat'), 'TRANSACTIONAL'


def deps_of(name):
    t = text_of[name]
    d = set(re.findall(r"ref\('([^']+)'\)", t))
    d |= set(re.findall(r"""['"]model['"]\s*:\s*['"]([^'"]+)['"]""", t))   # jinja stitches: ref(src.model) over a 'model' list
    y = gen.yaml_block(t) or {}
    sm_ = y.get('source_model')
    if isinstance(sm_, str):
        d.add(sm_)
    elif isinstance(sm_, list):
        d |= set(sm_)
    return sorted(x for x in d if x in paths), sorted(set(re.findall(r"source\('([^']+)',\s*'([^']+)'\)", t)))


models = {}
for n, p in sorted(paths.items()):
    layer, schema = layer_of(p)
    rel = os.path.relpath(p, M).split(os.sep)
    tags = [layer] + ([rel[1], LOBTAG[{'partner': {'opus': 'op', 'maximus': 'mp'}, 'travel': {'opus': 'ot', 'maximus': 'mt'}}[rel[2]][rel[1]]]] if rel[0] == 'intermediate' else ['raw_vault'])
    dep, src = deps_of(n)
    models[n] = dict(layer=layer, schema=schema, path=os.path.relpath(p, ROOT), tags=tags, depends_on=dep,
                     sources=[f'{a}.{b}' for a, b in src])


def lob_of_name(n):
    m = re.match(r'^stg2_(op|ot|mp|mt)_', n)
    if m:
        return m.group(1)
    for s, c in SFX.items():
        if n.endswith('_' + s):
            return c
    m = re.search(r'_(op|ot|mp|mt)$', n)
    return m.group(1) if m else None


# ------------------------------------------------------------------ column lineage from the lineage rows
rows = sm.build_rows()
feeds = collections.defaultdict(list)   # (SAT, LOB_CODE, COL) -> feeds
LOBCODE = {v: k for k, v in LOBNAME.items()}
for r in rows:
    m = re.fullmatch(r"NULLIF\(TRIM\(TO_VARCHAR\((.*)\)\), ''\)", r['expr'], re.S)
    feeds[(r['sat'], LOBCODE[r['lob']], r['col'])].append(dict(
        staging_model=r['model'], expression=(m.group(1) if m and r['kind'] in ('plain', 'vscalar') else r['expr']), kind=r['kind'],
        source_table_tag=r['tag'],
        raw=dict(database=r['raw_db'], schema=r['raw_schema'], table=r['raw_table'], column=r['raw_col']) if r['raw_table'] else None))


def py_list(text, var):
    m = re.search(rf"set {var}\s*=\s*(\[.*?\])\s*-?%\}}", text, re.S)
    if not m:
        return None
    try:
        return ast.literal_eval(m.group(1))
    except Exception:
        return None


def has_col(text, col):
    c = col.lower()
    return bool(re.search(rf'\bas\s+{c}\b', text, re.I)) or bool(re.search(rf"'{c}'", text, re.I)) or bool(re.search(rf'\b{c}\b', text, re.I))


sats = {}
issues = []
for sat_file in sorted(n for n in paths if n.startswith('sat_') and models[n]['layer'] in ('sat', 'aug_sat')):
    st = text_of[sat_file]
    y = gen.yaml_block(st)
    pay = [c.upper() for c in (y.get('src_payload') or [])]
    cdk = [c.upper() for c in (y.get('src_cdk') or [])]
    ma = 'ma_sat(' in st
    merged_src = y['source_model']
    sat_cols = list(dict.fromkeys(cdk + pay))
    chain = dict(merged_sat=sat_file, merged_feed=merged_src, kind='multi-active' if ma else 'standard', per_lob={})
    per_lob = {}
    ptext = text_of[merged_src]
    if ma:
        stg2s = [d for d in models[merged_src]['depends_on'] if d.startswith('stg2_')]
        for s2 in stg2s:
            lob = lob_of_name(s2)
            per_lob.setdefault(lob, dict(lob_sat=None, stg2=[], lob_stitch=None))['stg2'].append(s2)
    else:
        for ls in models[merged_src]['depends_on']:
            if models[ls]['layer'] != 'lob_sat':
                continue
            lob = lob_of_name(ls)
            ly = gen.yaml_block(text_of[ls])
            s2 = ly['source_model']
            s2y = gen.yaml_block(text_of[s2])
            nxt = s2y['source_model']
            ent = dict(lob_sat=ls, stg2=[s2], lob_stitch=nxt if models[nxt]['layer'] == 'lob_stitch' else None)
            per_lob[lob] = ent
    chain['per_lob'] = {LOBNAME[k]: v for k, v in per_lob.items()}
    systems = sorted({'OPUS' if k in ('op', 'ot') else 'MAXIMUS' for k in per_lob})
    # merged-layer column lists
    merged_payload = set(c.upper() for c in (py_list(ptext, 'payload') or [])) if not ma else None
    cols = {}
    for col in sat_cols:
        ent = dict(is_multi_active_key=col in cdk, merged_sat=dict(present=col in pay or col in cdk),
                   merged_feed=dict(model=merged_src, present=(col in merged_payload) if merged_payload is not None else has_col(ptext, col)),
                   per_lob={})
        for lob, info in per_lob.items():
            lobkey = LOBNAME[lob]
            f = feeds.get((sat_file.upper(), lob, col), [])
            e = dict(feeds=f)
            if not ma:
                lsy = gen.yaml_block(text_of[info['lob_sat']])
                lsp = [c.upper() for c in (lsy.get('src_payload') or [])]
                e['lob_sat'] = dict(model=info['lob_sat'], present=col in lsp)
            s2 = info['stg2'][0] if not ma else None
            if ma:
                srcs = []
                for s2n in info['stg2']:
                    s2y = gen.yaml_block(text_of[s2n])
                    der = {k.upper(): v for k, v in (s2y.get('derived_columns') or {}).items()}
                    hcols = [c.upper() for c in ((s2y.get('hashed_columns') or {}).get('HASHDIFF', {}) or {}).get('columns', [])]
                    srcs.append(dict(model=s2n, present=col in der or col in hcols, expression=der.get(col), source_model=s2y.get('source_model')))
                e['stg2'] = srcs
            else:
                s2y = gen.yaml_block(text_of[s2])
                der = {k.upper(): v for k, v in (s2y.get('derived_columns') or {}).items()}
                hcols = [c.upper() for c in ((s2y.get('hashed_columns') or {}).get('HASHDIFF', {}) or {}).get('columns', [])]
                e['stg2'] = dict(model=s2, present=col in hcols or col in der, expression=der.get(col), hashed=col in hcols)
                if info['lob_stitch']:
                    stt = text_of[info['lob_stitch']]
                    oc = [c.lower() for c in (py_list(stt, 'output_columns') or [])]
                    pad = bool(re.search(rf'cast\(null as \w+\)\s+as\s+{col.lower()}\b', stt, re.I))
                    present = (col.lower() in oc) or bool(re.search(rf'\bas\s+{col.lower()}\b', stt, re.I))
                    e['lob_stitch'] = dict(model=info['lob_stitch'], present=present, null_padded=pad,
                                           priority=[x['staging_model'] for x in f])
            e['_layers'] = [e[k]['present'] if isinstance(e[k], dict) else all(x['present'] for x in e[k]) for k in ('lob_sat', 'stg2', 'lob_stitch') if k in e]
            e['_supplies'] = bool(f) or any(e['_layers'])
            if e['_supplies']:
                ent['per_lob'][lobkey] = e
        cols[col] = ent
        # issues: a column present in the merged sat but missing in a layer of a LOB that feeds it (or the other way round)
        for lobkey, e in ent['per_lob'].items():
            layer_state = []
            if 'lob_sat' in e:
                layer_state.append(('lob_sat', e['lob_sat']['present']))
            if isinstance(e['stg2'], dict):
                layer_state.append(('stg2', e['stg2']['present']))
            else:
                layer_state.append(('stg2', all(x['present'] for x in e['stg2'])))
            if 'lob_stitch' in e:
                layer_state.append(('lob_stitch', e['lob_stitch']['present']))
            missing = [n for n, v in layer_state if not v]
            if missing:
                issues.append(dict(sat=sat_file, column=col, lob=lobkey, issue=f'column missing in layer(s): {", ".join(missing)}'))
            e.pop('_layers', None)
            e.pop('_supplies', None)
        if not ent['merged_sat']['present'] or not ent['merged_feed']['present']:
            issues.append(dict(sat=sat_file, column=col, lob=None, issue='column missing in the merged layer'))
    sats[sat_file] = dict(kind=chain['kind'], systems=systems, layer=models[sat_file]['layer'], chain=chain,
                          primary_key=y.get('src_pk'), extra_columns=y.get('src_extra_columns'), multi_active_key=cdk, columns=cols)

# ------------------------------------------------------------------ optional manifest cross-check
manifest_check = None
if '--manifest' in sys.argv:
    mp = sys.argv[sys.argv.index('--manifest') + 1]
    mf = json.load(open(mp))
    edges = {}
    for uid, nd in mf['nodes'].items():
        if nd.get('resource_type') == 'model' and nd.get('package_name') == mf['metadata'].get('project_name', nd.get('package_name')):
            edges[nd['name']] = sorted(x.split('.')[-1] for x in nd['depends_on'].get('nodes', []) if x.startswith('model.'))
    diff = []
    for n, mm in models.items():
        a, b = set(mm['depends_on']), set(edges.get(n, []))
        if a != b:
            diff.append(dict(model=n, only_in_files=sorted(a - b), only_in_manifest=sorted(b - a)))
    manifest_check = dict(manifest=mp, models_in_manifest=len(edges), models_in_files=len(models), models_not_in_manifest=sorted(set(models) - set(edges)),
                          edge_differences=diff)

out = dict(
    meta=dict(generated_at=datetime.datetime.now().isoformat(timespec='seconds'), project='insurance_dbt (BGIL_DBT_V2)',
              generated_by='validation/tools/v2gen/gen_lineage_json.py', source='model files (ref + AutomateDV source_model edges, yaml payloads, stitch outputs)',
              layers_in_order=['stg1 (staging / resolvers / unpivots)', 'stg2', 'lob_stitch', 'lob_sat', 'vault_stitch (merged stitch / union feed)', 'sat / aug_sat (merged)'],
              counts=dict(models=len(models), sats=len(sats), sat_columns=sum(len(s['columns']) for s in sats.values()), issues=len(issues)),
              manifest_check=manifest_check),
    issues=issues, sats=sats, models=models)
json.dump(out, open(OUT, 'w'), indent=1)
print('models', len(models), '| sats', len(sats), '| columns', out['meta']['counts']['sat_columns'], '| issues', len(issues), '| KB', round(os.path.getsize(OUT) / 1024))
print('written', OUT)
