#!/usr/bin/env python3
"""Write dbt_project_config.json: the whole BGIL_DBT_V2 project in JSON notation, read from the dbt files.

Contents
  project / database / vars      from dbt_project.yml and profiles.yml
  sources                         every source() with resolved database / schema and its tables
  models                          one entry per model:
      name, path, layer, system, lob, database, schema, materialized, fqn, tags-free facts
      refs            models it reads (ref() and jinja {'model': ...} source lists), in file order
      sources         raw tables it reads directly (source())
      raw_table       driving raw table (own source(), else that of its first ref that has one)
      metadata        the model's yaml_metadata block as written (AutomateDV config: source_model, hashed_columns,
                      derived_columns, src_pk, src_payload, src_hashdiff, src_cdk, src_nk, src_fk, ...)
      keys            stg2 only: per hash key (not HASHDIFF) the NK column / expression and its key_sources
                      [{eval_model, key_expr}] = model the key is read from and the complete key expression
                      (lob stitch keys resolved to the stitch's own sources)
      key_sources     lob stitch only: [{eval_model, key_expr}] per source of the stitch
      parent_hkey     merged / augmented sat only: src_pk without _SYSTEM (e.g. PARTY_HKEY)

Used by the validation procs (e.g. UTILS.TEST_SP_SAT_PK_NULL_SUMMARY) after upload to the internal stage @UTILS.DBT_JSON_CONFIG.
Re-run after any model change:   python3 BGIL_DBT_V2/dbt_json_config/gen_dbt_project_config.py
"""
import glob
import json
import os
import re

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..'))                 # BGIL_DBT_V2
MODELS = os.path.join(ROOT, 'models')
OUT = os.path.join(HERE, 'dbt_project_config.json')

proj = yaml.safe_load(open(os.path.join(ROOT, 'dbt_project.yml')))
profiles = yaml.safe_load(open(os.path.join(ROOT, 'profiles.yml')))
pvars = proj.get('vars', {}) or {}
prof = profiles[proj['profile']]
DB = prof['outputs'][prof.get('target', 'dev')]['database']

# ---------------------------------------------------------------- files
paths = {}
for f in sorted(glob.glob(os.path.join(MODELS, '**', '*.sql'), recursive=True)):
    paths[os.path.splitext(os.path.basename(f))[0]] = f
_text = {}


def text(model):
    """Model file text without Jinja comments ({# ... #}) and whole-line SQL comments (-- ...), so commented-out old
    code (e.g. the '-- old code' blocks in resolvers) adds no refs or keys."""
    if model not in _text:
        t = open(paths[model]).read() if model in paths else None
        if t is not None:
            t = re.sub(r'\{#.*?#\}', '', t, flags=re.S)
            t = re.sub(r'(?m)^[ \t]*--.*$', '', t)
        _text[model] = t
    return _text[model]


def yaml_meta(model):
    t = text(model)
    m = t and re.search(r'\{%-?\s*set yaml_metadata\s*-?%\}(.*?)\{%-?\s*endset', t, re.S)
    if not m:
        return None
    try:
        return yaml.safe_load(m.group(1))
    except yaml.YAMLError:
        return yaml.safe_load(re.sub(r'\{\{.*?\}\}', 'JINJA', m.group(1)))


def refs(model):
    """Models this one reads: AutomateDV source_model (yaml_metadata), ref('x'), jinja {'model': 'x'} lists; file order."""
    out = []
    sm = (yaml_meta(model) or {}).get('source_model')
    if isinstance(sm, str):
        out.append(sm)
    elif isinstance(sm, list):
        out += [x for x in sm if isinstance(x, str)]
    elif isinstance(sm, dict):                      # {source_name: table} form
        out += [v for v in sm.values() if isinstance(v, str)]
    found = re.findall(r"ref\(\s*'([a-z0-9_]+)'\s*\)|'model':\s*'([a-z0-9_]+)'", text(model) or '')
    out += [a or b for a, b in found]
    return [x for x in dict.fromkeys(out) if x in paths]


# ---------------------------------------------------------------- sources
def resolve_var(v):
    m = re.search(r"var\('([^']+)'(?:\s*,\s*'([^']*)')?\)", str(v))
    return pvars.get(m.group(1), m.group(2)) if m else v


sources = []
src_loc = {}
for y in sorted(glob.glob(os.path.join(MODELS, '**', '*.yml'), recursive=True)):
    d = yaml.safe_load(open(y)) or {}
    for s in d.get('sources', []) or []:
        db, sch = resolve_var(s.get('database')), resolve_var(s.get('schema'))
        src_loc[s['name']] = (db, sch)
        sources.append({
            'name': s['name'],
            'database': db,
            'schema': sch,
            'file': os.path.relpath(y, ROOT),
            'tables': [t['name'] for t in s.get('tables', []) or []],
        })


def own_sources(model):
    out = []
    for sn, tn in re.findall(r"source\(\s*'([^']+)'\s*,\s*'([^']+)'\s*\)", text(model) or ''):
        db, sch = src_loc.get(sn, (None, None))
        out.append(f'{db}.{sch}.{tn}'.upper())
    return list(dict.fromkeys(out))


def raw_table(model, seen=None):
    seen = seen or set()
    if model in seen or not text(model):
        return None
    seen.add(model)
    own = own_sources(model)
    if own:
        return own[0]
    for r in refs(model):
        t = raw_table(r, seen)
        if t:
            return t
    return None


# ---------------------------------------------------------------- layer / system / lob / schema / materialized
def classify(model):
    rel = os.path.relpath(paths[model], MODELS).replace(os.sep, '/')
    parts = rel.split('/')
    system = lob = None
    m = re.match(r'intermediate/([^/]+)/([^/]+)/', rel)
    if m:
        system, lob = m.group(1).upper(), m.group(2).upper()
    if rel.startswith('intermediate/'):
        sub = parts[3] if len(parts) > 4 else ''
        if sub == 'staging':
            n = model
            layer = ('resolver' if n.startswith('resolved_') else
                     'unpivot' if n.startswith(('up_', 'unpivot_')) else
                     'kyc_stage' if n.startswith('stage_kyc') else 'stg1')
        elif sub == 'stage_2':
            layer = {'hub': 'stg2_hub', 'link': 'stg2_link'}.get(parts[4] if len(parts) > 5 else '', 'stg2')
        else:
            layer = {'stitch': 'lob_stitch', 'lob_sats': 'lob_sat'}.get(sub, sub or 'intermediate')
    elif rel.startswith('raw_vault/'):
        sub = parts[1]
        if sub == 'satellites':
            layer = 'aug_sat' if len(parts) > 3 and parts[2] == 'augmented' else 'sat'
        elif sub == 'stitch':
            layer = 'vault_union' if model.startswith('union_') else 'vault_stitch'
        else:
            layer = {'hubs': 'hub', 'links': 'link'}.get(sub, sub)
    else:
        layer = parts[0]
    # +schema / +materialized from dbt_project.yml, walked down the folder path; config() in the file wins
    node = proj.get('models', {}).get(proj['name'], {}) or {}
    schema, mat = node.get('+schema'), node.get('+materialized')
    for p in parts[:-1]:
        node = node.get(p) if isinstance(node, dict) else None
        if not isinstance(node, dict):
            break
        schema = node.get('+schema', schema)
        mat = node.get('+materialized', mat)
    cm = re.search(r"config\([^)]*materialized\s*=\s*'([a-z_]+)'", text(model) or '')
    if cm:
        mat = cm.group(1)
    return rel, layer, system, lob, (schema or prof['outputs'][prof.get('target', 'dev')]['schema']), mat


# ---------------------------------------------------------------- key expressions
def strip_prefix(nk):
    """'HUB_PARTY|' || (expr)  ->  expr. The literal prefix never changes NULL-ness, it only hides blanks."""
    e = str(nk).strip()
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
    """[(eval_model, key_expr)]: jinja sources list ('model' + 'key_expr') or plain SQL '<expr> as parent_bk ... from ref()'."""
    if model in STITCH_OVERRIDES:
        return STITCH_OVERRIDES[model]
    t = text(model) or ''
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


def ks(pairs):
    return [{'eval_model': ev, 'key_expr': ex} for ev, ex in pairs]


# ---------------------------------------------------------------- models
models = []
for name in sorted(paths):
    rel, layer, system, lob, schema, mat = classify(name)
    meta = yaml_meta(name)
    m = {
        'name': name,
        'path': 'models/' + rel,
        'layer': layer,
        'system': system,
        'lob': lob,
        'database': DB,
        'schema': schema,
        'materialized': mat,
        'fqn': f'{DB}.{schema}.{name}'.upper(),
        'refs': refs(name),
        'sources': own_sources(name),
        'raw_table': raw_table(name),
    }
    if meta is not None:
        m['metadata'] = meta
    if layer == 'lob_stitch':
        m['key_sources'] = ks(stitch_keys(name))
    if layer in ('stg2', 'stg2_hub', 'stg2_link') and meta:
        hc = meta.get('hashed_columns') or {}
        dc = meta.get('derived_columns') or {}
        sm = meta.get('source_model')
        keys = []
        for hk, nk in hc.items():
            if not isinstance(nk, str):           # HASHDIFF / composite hashdiff blocks
                continue
            nk_expr = dc.get(nk, nk)
            key = strip_prefix(nk_expr)
            if sm and sm.startswith('stitch_') and key.upper() == 'PARENT_BK':
                src = ks(stitch_keys(sm))
            else:
                src = ks([(sm, key)])
            k = {'hkey': hk, 'nk_column': nk, 'nk_expr': nk_expr, 'key_sources': src}
            if not src:
                k['note'] = f'NO KEY EXPRESSION FOUND IN {sm}'
            keys.append(k)
        m['keys'] = keys
    if layer in ('sat', 'aug_sat') and meta and meta.get('src_pk'):
        m['parent_hkey'] = meta['src_pk'].replace('_SYSTEM_HKEY', '_HKEY')
    models.append(m)

# ---------------------------------------------------------------- lineage: source -> sat, level by level
M = {m['name']: m for m in models}

LAYER_ORDER = [
    ('raw_table',    'raw source table (source())'),
    ('stg1',         'stg1: one cast view per raw table'),
    ('kyc_stage',    'stg1: KYC stage view'),
    ('resolver',     'stg1 resolver: stg1 joined to parent tables to resolve keys'),
    ('unpivot',      'stg1 unpivot: property pivot rows turned into columns per key'),
    ('lob_stitch',   'LOB stitch: latest row per key from each LOB source, coalesced'),
    ('stg2',         'stg2: hash key (PK) and HASHDIFF for the LOB sat'),
    ('lob_sat',      'LOB sat (INTERMEDIATE)'),
    ('vault_stitch', 'merged stitch: LOB sats of one system coalesced per key (STITCH_)'),
    ('vault_union',  'merged union: multi-active / union feed (UNION_)'),
    ('sat',          'merged sat (TRANSACTIONAL)'),
    ('aug_sat',      'merged augmented sat (TRANSACTIONAL)'),
]


def driving_chain(model, seen=None):
    """[model, its driving ref, ..., model that reads the raw table]: follows the first ref that reaches a source()."""
    seen = seen or set()
    if model in seen or model not in M:
        return None
    seen.add(model)
    if M[model]['sources']:
        return [model]
    for r in M[model]['refs']:
        c = driving_chain(r, seen)
        if c:
            return [model] + c
    return None


def level(name, **extra):
    m = M[name]
    d = {'layer': m['layer'], 'name': name, 'fqn': m['fqn']}
    d.update({k: v for k, v in extra.items() if v not in (None, [], '')})
    return d


def leg_list(feed):
    """[(lob_sat or None, stg2)] of a merged feed, in feed order."""
    out = []
    for r in M[feed]['refs']:
        rm = M.get(r)
        if not rm:
            continue
        if rm['layer'] == 'stg2':
            out.append((None, r))
        elif rm['layer'] == 'lob_sat':
            s2 = (rm.get('metadata') or {}).get('source_model')
            if s2 in M:
                out.append((r, s2))
    return list(dict.fromkeys(out))


lineage = []
for sat in models:
    if sat['layer'] not in ('sat', 'aug_sat'):
        continue
    pk = sat.get('parent_hkey')
    feed = (sat.get('metadata') or {}).get('source_model')
    entry = {'sat': sat['name'], 'layer': sat['layer'], 'fqn': sat['fqn'], 'pk': pk,
             'src_pk': (sat.get('metadata') or {}).get('src_pk'), 'feed': feed, 'paths': []}
    if feed not in M:
        entry['note'] = f'FEED MODEL {feed} NOT FOUND'
        lineage.append(entry)
        continue
    for lob_sat, s2 in leg_list(feed):
        st = M[s2]
        for k in st.get('keys', []):
            if k['hkey'] != pk:
                continue
            sm = (st.get('metadata') or {}).get('source_model')
            stitch = sm if M.get(sm, {}).get('layer') == 'lob_stitch' else None
            for src in k['key_sources'] or [{'eval_model': sm, 'key_expr': None}]:
                ev = src['eval_model']
                chain = driving_chain(ev) or [ev]
                lv = [{'layer': 'raw_table', 'name': M[chain[-1]]['raw_table'] if chain[-1] in M else None}]
                for i, c in enumerate(reversed(chain)):           # raw-side first
                    if c not in M:
                        continue
                    lower = chain[len(chain) - i] if i > 0 else None   # model below c in this path
                    joins = [r for r in M[c]['refs'] if r != lower]
                    lv.append(level(c, key_expr=src['key_expr'] if c == ev else None,
                                    joins=joins if M[c]['layer'] != 'stg1' else None))
                if stitch:
                    lv.append(level(stitch, key_expr='parent_bk'))
                lv.append(level(s2, hkey=k['hkey'], nk_expr=k['nk_expr']))
                if lob_sat:
                    lv.append(level(lob_sat, src_pk=(M[lob_sat].get('metadata') or {}).get('src_pk')))
                lv.append(level(feed))
                lv.append(level(sat['name'], src_pk=entry['src_pk']))
                lv = [{'level': i, **x} for i, x in enumerate(lv, 1)]
                entry['paths'].append({
                    'source_system': st['system'],
                    'lob': st['lob'],
                    'source_table': lv[0]['name'],
                    'key_expr': src['key_expr'],
                    'lineage': ' > '.join(x['name'] or '?' for x in lv),
                    'levels': lv,
                })
    if not entry['paths']:
        entry['note'] = f'NO STG2 KEY {pk} FOUND BELOW {feed}'
    lineage.append(entry)

config = {
    'description': 'BGIL_DBT_V2 project config in JSON notation, generated by dbt_json_config/gen_dbt_project_config.py '
                   'from the dbt files. Do not edit by hand; re-run the script after model changes.',
    'how_to_read': {
        'lineage': 'one entry per merged / augmented sat. paths = one per place its PK comes from (source system + LOB + '
                   'raw table + key). levels run from level 1 = raw source table up to the sat; "lineage" is the same '
                   'path on one line. key_expr sits on the level the key is read from, nk_expr / hkey on stg2, joins '
                   '= other models a resolver / unpivot / stitch also reads.',
        'models': 'every model of the project (flat, alphabetical) with its full dbt / AutomateDV config.',
        'sources': 'every dbt source with resolved database / schema and its tables.',
        'layers': 'layer names used in lineage and models, from source side to sat side.',
    },
    'project': proj['name'],
    'database': DB,
    'vars': pvars,
    'layers': [{'layer': k, 'description': v} for k, v in LAYER_ORDER] +
              [{'layer': 'stg2_hub', 'description': 'stg2 for a hub (hash key + NK only)'},
               {'layer': 'stg2_link', 'description': 'stg2 for a link (link key + leg hash keys)'},
               {'layer': 'hub', 'description': 'hub (TRANSACTIONAL)'},
               {'layer': 'link', 'description': 'link (TRANSACTIONAL)'}],
    'counts': {
        'models': len(models),
        'sats_in_lineage': len(lineage),
        'lineage_paths': sum(len(x['paths']) for x in lineage),
        'by_layer': {k: sum(1 for x in models if x['layer'] == k) for k in sorted({x['layer'] for x in models})},
    },
    'lineage': lineage,
    'sources': sources,
    'models': models,
}
with open(OUT, 'w') as fh:
    json.dump(config, fh, indent=1)
    fh.write('\n')
print(f"{len(models)} models, {len(lineage)} sats, {config['counts']['lineage_paths']} lineage paths -> {OUT} "
      f"({os.path.getsize(OUT) / 1e6:.1f} MB)")
print(config['counts']['by_layer'])
