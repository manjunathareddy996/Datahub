"""Generate BGIL_DBT_V2 satellite files from the old BGIL_DBT LOB builds.

Usage: python3 gen.py <sat_name> [--write]
Reads the live old models (never build_artifacts), resolves each LOB's sources, and emits
stg2 / stitch / LOB sat / raw_vault stitch / merged sat in the sat_party_employment pattern.
"""
import glob, os, re, sys, json
import yaml, jinja2

ROOT = '/home/shaikh-ashraf/Documents/LUMIQ_GIT/Datahub'
OLD = ROOT + '/BGIL_DBT'
V2 = ROOT + '/BGIL_DBT_V2/models'
LOBS = {  # order = priority inside a system: op before ot, mp before mt
    'op': dict(proj='opus_partner_dv_dbt', system='OPUS', domain='partner', sysdir='opus'),
    'ot': dict(proj='opus_travel_dv_dbt', system='OPUS', domain='travel', sysdir='opus'),
    'mp': dict(proj='maximus_partner_dv_dbt', system='MAXIMUS', domain='partner', sysdir='maximus'),
    'mt': dict(proj='maximus_travel_dv_dbt', system='MAXIMUS', domain='travel', sysdir='maximus'),
}
SAT_SFX = {'op': 'opus_prtnr', 'ot': 'opus_trv', 'mp': 'maxi_prtnr', 'mt': 'maxi_trv'}  # lob-sat suffix only
TAG_PREFIX = re.compile(r'^(OPUS_PARTNER_|OPUS_TRAVEL_|MAXIMUS_PARTNER_|MAXIMUS_TRAVEL_)')
WARN = []
# variant sats: cols = columns built as VARIANT objects in the stitch; extras = source columns read but not in the sat
VARIANT_CFG = {
    'sat_common_contact': dict(cols=['MOBILE_NUMBER', 'EMAIL_ADDRESS', 'LANDLINE_NUMBER', 'ALTERNATE_EMAIL_ADDRESS'], extras=[]),
    'sat_common_address': dict(cols=['ADDRESS'], extras=['ADDRESS_LINE_1', 'ADDRESS_LINE_2', 'ADDRESS_LINE_3']),
    'sat_party_identification': dict(cols=['AADHAAR_NUMBER', 'GSTIN', 'PAN_NUMBER', 'PASSPORT_NUMBER', 'VOTER_ID_NUMBER', 'CKYCNUMBER'], extras=[]),
}


def newrel(rel):
    """Map a path in the old layer-first layout to the source-first layout (sources/<system>/<lob>/..., shared/...)."""
    parts = rel.split('/')
    CODE = {'op': ('opus', 'partner'), 'ot': ('opus', 'travel'), 'mp': ('maximus', 'partner'), 'mt': ('maximus', 'travel')}
    SFX = {'_opus_prtnr': ('opus', 'partner'), '_opus_trv': ('opus', 'travel'), '_maxi_prtnr': ('maximus', 'partner'), '_maxi_trv': ('maximus', 'travel')}
    if parts[0] == 'staging':
        return '/'.join(['intermediate', parts[1], parts[2], 'staging'] + parts[3:])
    if parts[0] == 'intermediate':
        if parts[1] == 'stage_2':
            return '/'.join(['intermediate', parts[2], parts[3], 'stage_2'] + parts[4:])
        name = os.path.splitext(parts[-1])[0]
        if parts[1] == 'stitch':
            s, d = CODE[name.rsplit('_', 1)[-1]]
        else:
            s, d = [v for k, v in SFX.items() if name.endswith(k)][0]
        return '/'.join(['intermediate', s, d, parts[1]] + parts[3:])
    if parts[0] == 'raw_vault':
        return '/'.join(['raw_vault'] + parts[1:])
    return rel


def warn(m):
    if m not in WARN:
        WARN.append(m)


_index = {}


def old_path(lob, name):
    key = (lob, name)
    if key not in _index:
        hits = glob.glob(f"{OLD}/{LOBS[lob]['proj']}/models/**/{name}.sql", recursive=True)
        _index[key] = hits[0] if hits else None
    return _index[key]


_v2 = {}


def v2_exists(name):
    if not _v2:
        for p in glob.glob(V2 + '/**/*.sql', recursive=True):
            _v2[os.path.basename(p)[:-4]] = p
    return name in _v2


PORTED = []


def port_unpivot(lob, name):
    """Port an old Maximus unpivot model into V2 staging: watermark removed, record_source prefix stripped."""
    if lob not in ('mt', 'mp') or not name.startswith(('up_mt__', 'unpivot_mt__', 'unpivot_aug_mp__', 'unpivot_mp__', 'up_mp__')):
        return False
    p = old_path(lob, name)
    if not p:
        return False
    txt = read(p)
    txt = re.sub(r"\n--\s*INCREMENTAL VIEW.*?\n\n", "\n", txt, flags=re.S)
    txt = re.sub(r"\{%-?\s*set sat_rel[^\n]*\n", "", txt)
    txt = re.sub(r"\{%-?\s*set is_full_load[^\n]*\n", "", txt)
    txt = re.sub(r"\n\s*\{%-?\s*if not is_full_load\s*%\}.*?\{%-?\s*endif\s*%\}", "", txt, flags=re.S)
    pre = 'MAXIMUS_TRAVEL_' if lob == 'mt' else 'MAXIMUS_PARTNER_'
    txt = txt.replace("'" + pre, "'")
    txt = txt.replace('stg_maximus__', f'stg_{lob}__')
    hdr = "-- Copied from %s. The old custom watermark (adapter.get_relation on the sat + rec_refresh_at filter)\n-- is REMOVED: this view always reads the full source.\n" % LOBS[lob]['proj']
    lines = txt.split('\n')
    txt = '\n'.join([lines[0], hdr.rstrip('\n')] + lines[1:])
    dom = 'travel' if lob == 'mt' else 'partner'
    dest = f'{V2}/intermediate/maximus/{dom}/staging/unpivot/{name}.sql'
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, 'w').write(txt)
    v2_exists('x')
    _v2[name] = dest
    PORTED.append(name)
    for r in re.findall(r"ref\('([^']+)'\)", txt):
        if not v2_exists(r) and not port_model(lob, r) and not port_unpivot(lob, r):
            warn(f'[{lob}] ported unpivot {name} needs {r}, not found in V2 or old')
    return True


def port_model(lob, name):
    """Port an old Opus Partner KYC stage / resolver model into V2 (only the stg1 ref names change)."""
    if lob != 'op' or not name.startswith(('stage_kyc__', 'res_kyc__', 'stg_op__')):
        return False
    old_name = name.replace('stg_op__', 'stg_partner__') if name.startswith('stg_op__') else name
    p = old_path(lob, old_name)
    if not p:
        return False
    txt = read(p).replace('stg_partner__', 'stg_op__')
    dest = f'{V2}/intermediate/opus/partner/staging/' + ('' if name.startswith('stg_op__') else 'kyc/') + f'{name}.sql'
    ysrc = read(f'{V2}/intermediate/opus/partner/staging/_partner__sources.yml')
    for tbl in re.findall(r"source\('[^']+',\s*'([^']+)'\)", txt):
        if tbl not in ysrc:
            warn(f'[{lob}] ported {name}: source table {tbl} not in V2 _partner__sources.yml')
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, 'w').write(txt)
    v2_exists('x')
    _v2[name] = dest
    PORTED.append(name)
    for r in re.findall(r"ref\('([^']+)'\)", txt):
        if not v2_exists(r):
            if not port_model(lob, r):
                warn(f'[{lob}] ported {name} needs {r}, not found in V2 or old')
    return True


def v2_model(lob, name):
    """Map an old stg1 / resolved model name to its V2 name."""
    cands = [name]
    if lob == 'op':
        cands.append(name.replace('stg_partner__', 'stg_op__'))
    if lob == 'ot':
        cands.append(name.replace('stg_travel__', 'stg_ot__'))
    if lob in ('mp', 'mt'):
        cands.append(name.replace('stg_maximus__', f'stg_{lob}__'))
        cands.append(name.replace('stg_maximus_travel__', 'stg_mt__'))
        cands.append(name.replace('stg_maximus_partner__', 'stg_mp__'))
    for c in cands:
        if v2_exists(c):
            return c
    if port_model(lob, name) or port_unpivot(lob, name):
        return name
    warn(f'[{lob}] V2 model for old {name} not found (tried {cands})')
    return cands[-1]


KW = set('like ilike between distinct over partition order desc asc row_number current_date current_timestamp case when then else end is not null and or in as cast varchar timestamp_ntz timestamp_tz date number int integer float double trim upper lower nullif coalesce to_varchar md5 regexp_replace concat left right substr substring iff string boolean true false from select by b'.split())
_cols = {}


def columns_of(model, depth=0):
    """Column names (lower) exposed by a V2 model; follows `b.*` / select * from ref() chains."""
    if model in _cols:
        return _cols[model]
    v2_exists('x')
    p = _v2.get(model)
    if not p or depth > 4:
        return set()
    txt = read(p)
    cols = set(m.lower() for m in re.findall(r'\bas\s+"?([A-Za-z_][A-Za-z0-9_]*)"?', txt, re.I))
    if re.search(r'\b\w+\.\*', txt) or re.search(r'select\s+\*', txt, re.I):
        for r in re.findall(r"ref\('([^']+)'\)", txt):
            cols |= columns_of(r, depth + 1)
    _cols[model] = cols
    return cols


def check_cols(lob, sat, lf):
    if lf['model'].startswith(('up_', 'unpivot')):
        return
    avail = columns_of(lf['model'])
    if not avail:
        warn(f'[{lob}] {sat}: cannot read columns of V2 model {lf["model"]}')
        return
    for label, expr in [('key', lf['key_expr']), ('ldts', lf['ldts'])] + [(c['tgt'], c['expr']) for c in lf['cols']]:
        e = re.sub(r"'[^']*'", ' ', expr)
        e = re.sub(r'::\w+', ' ', e)
        for tok in re.findall(r'(?<![\w.])([A-Za-z_]\w*)\b(?!\s*\()', e):
            if tok.lower() in KW or tok.lower() in avail:
                continue
            warn(f'[{lob}] {sat}: column {tok} ({label}) not found in V2 {lf["model"]}')


def split_top(s):
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == '(':
            depth += 1
        elif ch == ')':
            depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur); cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur)
    return out


def read(p):
    return open(p).read()


def yaml_block(text):
    m = re.search(r"yaml_metadata\s*-?%\}(.*?)\{%-?\s*endset", text, re.S)
    return yaml.safe_load(m.group(1)) if m else None


def eval_stitch(text):
    """Evaluate the sources/output_columns/coalesce_rules `set` blocks of an old stitch view."""
    class _A:
        @staticmethod
        def hash(**k): return ''
    env = jinja2.Environment()
    t = env.from_string(text)
    mod = t.make_module({'config': lambda **k: '', 'ref': lambda n: n,
                         'stitch_incremental': lambda **k: '', 'automate_dv': _A})
    return dict(sources=mod.sources, output_columns=mod.output_columns, coalesce_rules=mod.coalesce_rules)


def strip_parens(s):
    s = s.strip()
    while s.startswith('(') and s.endswith(')'):
        depth = 0
        ok = True
        for i, ch in enumerate(s):
            depth += ch == '('
            depth -= ch == ')'
            if depth == 0 and i < len(s) - 1:
                ok = False
                break
        if not ok:
            break
        s = s[1:-1].strip()
    return s


def split_nk(nk):
    m = re.match(r"^'([A-Z_]+)\|'\s*\|\|\s*(.*)$", nk.strip(), re.S)
    if not m:
        return None, nk
    return m.group(1), strip_parens(m.group(2))


def is_null_expr(e):
    return e is None or re.match(r"^\s*cast\(null", str(e), re.I) is not None or str(e).strip().lower() == 'null'


class Leaf(dict):
    pass


def stage_leaf(lob, stage_name, key_alias, payload_map, ldts_override=None):
    """Resolve an old stg2 (a stage() over a stg1 / resolved model) into a leaf source.
    payload_map: list of (stage_column, target_column, cast)."""
    p = old_path(lob, stage_name)
    if not p:
        warn(f'[{lob}] old stage {stage_name} not found')
        return None
    y = yaml_block(read(p))
    d = y.get('derived_columns', {})
    h = y.get('hashed_columns', {})
    nk_name = h.get(key_alias)
    nk = d.get(nk_name) if nk_name else None
    if nk is None:
        warn(f'[{lob}] {stage_name}: key {key_alias} not resolvable')
        return None
    prefix, key_expr = split_nk(nk)
    cols = []
    passthrough = 'include_source_columns=true' in read(p)
    for sc, tgt, cast in payload_map:
        expr = d.get(sc)
        if expr is None and sc.upper() in d:
            expr = d[sc.upper()]
        if expr is None and passthrough:
            expr = sc  # the stage passes the source column through unchanged
        if expr is None:
            continue  # column not carried by this source
        if is_null_expr(expr):
            continue
        expr = str(expr)
        if expr.startswith('!'):  # AutomateDV constant: '!X' means the literal 'X'
            expr = "'" + expr[1:].replace("'", "''") + "'"
        cols.append(dict(expr=expr, tgt=tgt.lower(), cast=cast))
    rs = str(d.get('RECORD_SOURCE', '')).lstrip('!')
    return Leaf(model=y['source_model'], key_expr=key_expr, prefix=prefix,
                ldts=str(d.get('LOAD_DATETIME', ldts_override or 'inc_job_updated_at')), cols=cols,
                tag=TAG_PREFIX.sub('', rs), stage=stage_name, derived=d)


def from_stitch_text(lob, text, key_alias, prefix, payload=None):
    ev = eval_stitch(text)
    out = []
    for s in ev['sources']:
        model = s['model']
        pm = [(c['src'], c['tgt'], None) for c in s['columns'] if payload is None or c['tgt'].upper() in payload]
        if model.startswith('stg2_'):
            lf = stage_leaf(lob, model, s['key_column'], pm)
            if lf is None:
                continue
            lf['tag'] = TAG_PREFIX.sub('', s.get('source_tag', lf['tag']))
        else:
            lf = Leaf(model=model, key_expr=s['key_column'], prefix=prefix, ldts=s['ldts_column'],
                      cols=[dict(expr=c['src'], tgt=c['tgt'].lower(), cast=None) for c in s['columns'] if payload is None or c['tgt'].upper() in payload],
                      tag=TAG_PREFIX.sub('', s.get('source_tag', '')))
        lf['alias'] = s['alias']
        out.append(lf)
    return out, ev



OBJ_RE = re.compile(r"^\s*TO_JSON\(\s*OBJECT_CONSTRUCT(?:_KEEP_NULL)?\((.*)\)\s*\)\s*$", re.I | re.S)


def clean(e):
    return f"nullif(trim(to_varchar({e})), '')"


def apply_variants(lob, sat_name, leaves, payload):
    """Turn variant columns into kinds: vscalar / vobj / vraw; mark unpivot (instance) sources."""
    cfg = VARIANT_CFG.get(sat_name)
    if not cfg:
        return
    for lf in leaves:
        new = []
        lines = {}
        for c in lf['cols']:
            up = c['tgt'].upper()
            if up in cfg['extras']:
                lines[up] = c['expr']
                continue
            if up in cfg['cols']:
                m = OBJ_RE.match(c['expr'])
                if m:
                    c['kind'], c['args'] = 'vobj', m.group(1)
                else:
                    c['kind'] = 'vscalar'
            else:
                c['kind'] = 'plain'
            new.append(c)
        if lines:
            parts = [clean(lines[k]) for k in ('ADDRESS_LINE_1', 'ADDRESS_LINE_2', 'ADDRESS_LINE_3') if k in lines]
            comp = "iff(coalesce(%s) is null, null, array_to_string(array_construct_compact(%s), ', '))" % (', '.join(parts), ', '.join(parts))
            new.append(dict(expr=comp, tgt='address', cast=None, kind='vraw'))
        lf['cols'] = new
        ic = lf.get('inst_col')
        if lf['model'].startswith('up_mt__') or ic:
            lf['instance'] = True
            if lf['model'].startswith('up_mt__'):
                pth = _v2.get(lf['model']) or ''
                lit = re.findall(r"'([^']+)'\s+as\s+record_source", read(pth), re.I) if pth else []
                if lit:
                    lf['tag'] = lit[0]
                lf['ktag'] = f"record_source || '_' || {ic or 'contact_point_type'}"
            else:
                ex = (lf.get('derived') or {}).get(ic.upper(), ic)
                lf['ktag'] = f"'{lf['tag']}_' || ({ex})"


def sources_for(lob, sat_name):
    sp = old_path(lob, sat_name)
    if not sp:
        return None
    sat = yaml_block(read(sp))
    pk = sat['src_pk']
    payload = [c.upper() for c in sat['src_payload']]
    cfg = VARIANT_CFG.get(sat_name, {})
    cdk = [c.upper() for c in (sat.get('src_cdk') or [])]
    want = payload + [c for c in cfg.get('extras', []) + cdk if c not in payload]
    models = sat['source_model']
    models = models if isinstance(models, list) else [models]
    leaves = []
    coalesce = None
    cast_by_col = {}
    for m in models:
        mp = old_path(lob, m)
        if not mp:
            warn(f'[{lob}] {sat_name}: source {m} not found')
            continue
        body = read(mp)
        if 'stitch_incremental' in body and 'set sources' in body:
            lv, ev = from_stitch_text(lob, body, pk, None, want)
            coalesce = {k.lower(): v for k, v in ev['coalesce_rules'].items()}
            # prefix from the feeding stage, if any (stitch views have no NK of their own)
            leaves += lv
            continue
        y = yaml_block(body)
        if y and 'hashed_columns' in y:
            sm = y['source_model']
            smp = old_path(lob, sm)
            if smp and 'stitch_incremental' in read(smp):
                lv, ev = from_stitch_text(lob, read(smp), pk, None, want)
                coalesce = {k.lower(): v for k, v in ev['coalesce_rules'].items()}
                nk = y['derived_columns'].get(y['hashed_columns'].get(pk))
                prefix, _ = split_nk(nk) if nk else (None, None)
                for x in lv:
                    x['prefix'] = prefix
                leaves += lv
            else:
                lf = stage_leaf(lob, m, pk, [(c, c, None) for c in want])
                if lf:
                    leaves.append(lf)
            continue
        # plain satfeed: union of selects over ref()'d stages
        blocks = re.split(r'\bunion all\b', body, flags=re.I)
        for b in blocks:
            r = re.search(r"ref\('([^']+)'\)", b)
            if not r:
                continue
            stage = r.group(1)
            sel = b.split('select', 1)[1].split('from', 1)[0]
            key_alias, pm = None, []
            for item in [i.strip() for i in split_top(sel.replace('\n', ' ')) if i.strip()]:
                mm = re.match(r'^(.*?)\s+as\s+(\w+)$', item, re.I | re.S)
                if mm:
                    src, tgt = mm.group(1).strip(), mm.group(2)
                elif re.match(r'^\w+$', item):
                    src = tgt = item
                else:
                    continue
                cast = None
                if '::' in src:
                    src, cast = [x.strip() for x in src.split('::', 1)]
                if tgt == pk:
                    key_alias = src
                elif tgt.upper() in want:
                    pm.append((src, tgt, cast))
            if key_alias is None:
                warn(f'[{lob}] {m}: no key alias for {pk} in feeder {stage}')
                continue
            lf = stage_leaf(lob, stage, key_alias, pm)
            if lf:
                m2 = re.search(r"RECORD_SOURCE\s*\|\|\s*'_'\s*\|\|\s*(\w+)\s+as\s+RECORD_SOURCE", b, re.I)
                if m2:
                    lf['inst_col'] = m2.group(1)
                leaves.append(lf)
    # aliases and coalesce rules
    for i, lf in enumerate(leaves):
        lf['alias'] = f't{i}'
        lf['model'] = v2_model(lob, lf['model'])
    apply_variants(lob, sat_name, leaves, payload)
    rules = {}
    for c in payload:
        rules[c.lower()] = [lf['alias'] for lf in leaves if any(x['tgt'] == c.lower() for x in lf['cols'])]
    if coalesce is not None:
        # old stitch rules used its own aliases; ordering is identical to source order, so rebuilt rules match
        pass
    for lf in leaves:
        if not lf.get('instance'):
            check_cols(lob, sat_name, lf)
    prefixes = {lf['prefix'] for lf in leaves if lf.get('prefix')}
    prefix = sorted(prefixes)[0] if prefixes else None
    if len(prefixes) > 1:
        warn(f'[{lob}] {sat_name}: several key prefixes {prefixes}')
    for c, a in rules.items():
        if not a and c.upper() not in cfg.get('cols', []):
            warn(f'[{lob}] {sat_name}: payload column {c} has no source')
    return dict(cdk=cdk, variants=[c for c in payload if c in cfg.get('cols', [])], lob=lob, sat=sat_name, key=pk, prefix=prefix, payload=payload, sources=leaves, rules=rules,
                ma=('ma_sat' in read(sp)))


def merge_aliases_gen(sp):
    """Merge sources of one sat that read the same model/key/ldts/tag into one alias (columns combined)."""
    groups, order = {}, []
    for s in sp['sources']:
        k = (s['model'], s['key_expr'], s['ldts'], s['tag'], bool(s.get('instance')), s.get('ktag'))
        if k not in groups:
            groups[k] = dict(s, cols=list(s['cols']))
            order.append(k)
        else:
            have = {c['tgt'] for c in groups[k]['cols']}
            groups[k]['cols'] += [c for c in s['cols'] if c['tgt'] not in have]
    sp['sources'] = [groups[k] for k in order]
    for i, s in enumerate(sp['sources']):
        s['alias'] = f't{i}'
    sp['rules'] = {c.lower(): [s['alias'] for s in sp['sources'] if any(x['tgt'] == c.lower() for x in s['cols'])] for c in sp['payload']}


def get_sp(lob, sat, aug=None):
    """LOB spec of `sat`; when `aug` (an augmented sat name) is given its payload and sources are added to the same sat."""
    sp = sources_for(lob, sat)
    if not aug:
        return sp
    sa = sources_for(lob, aug)
    if not sa or not sa['sources']:
        return sp
    if sp is None or not sp['sources']:
        return sa
    apply_variants(lob, sat, sa['sources'], sa['payload'])
    if sp['key'] != sa['key']:
        warn(f"[{lob}] {sat} + {aug}: hash keys differ {sp['key']} vs {sa['key']}")
    if sp['cdk'] and sa['cdk'] and sp['cdk'] != sa['cdk']:
        warn(f"[{lob}] {sat} + {aug}: multi-active keys differ {sp['cdk']} vs {sa['cdk']}")
    sp = dict(sp)
    sp['payload'] = sp['payload'] + [c for c in sa['payload'] if c not in sp['payload']]
    sp['sources'] = sp['sources'] + sa['sources']
    sp['variants'] = sp['variants'] + [v for v in sa['variants'] if v not in sp['variants']]
    sp['ma'] = sp['ma'] or sa['ma']
    sp['cdk'] = sp['cdk'] or sa['cdk']
    sp['prefix'] = sp['prefix'] or sa['prefix']
    merge_aliases_gen(sp)
    return sp


# ----------------------------------------------------------------------------------------------
def ind(s, n):
    return '\n'.join((' ' * n + l) if l else l for l in s.split('\n'))


def short(sat):
    return sat[4:] if sat.startswith('sat_') else sat


def emit_stitch_lob(sp):
    lob, nm = sp['lob'], short(sp['sat'])
    srcs = []
    for lf in sp['sources']:
        cols = []
        for c in lf['cols']:
            cols.append("            {'expr': %r, 'tgt': %r, 'cast': %r}" % (c['expr'], c['tgt'], c['cast']))
        srcs.append("    {\n        'model': %r,\n        'alias': %r,\n        'key_expr': %r,\n        'ldts_column': %r,\n"
                    "        'columns': [\n%s\n        ],\n        'source_tag': %r\n    }" % (
                        lf['model'], lf['alias'], lf['key_expr'], lf['ldts'], ',\n'.join(cols), lf['tag']))
    srcs = ',\n'.join(srcs)
    out_cols = [c.lower() for c in sp['payload']]
    rules = ',\n'.join("    %r: [%s]" % (c, ', '.join(repr(a) for a in sp['rules'][c])) for c in out_cols if sp['rules'][c])
    null_cols = [c for c in out_cols if not sp['rules'][c]]
    out_cols = [c for c in out_cols if sp['rules'][c]]
    null_sql = ''.join(f"    cast(null as varchar) as {c},\n" for c in null_cols)
    return f"""{{{{ config(materialized='view') }}}}
-- INTERMEDIATE STITCH for {nm.upper()}_{lob.upper()} ({LOBS[lob]['system'].title()} {LOBS[lob]['domain'].title()}), {sp['key'].replace('_HKEY','')} grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_{lob}__{nm}, the single source_model of {sp['sat']}_{lob}.
{{%- set sources = [
{srcs}
] -%}}
{{%- set output_columns = {out_cols!r} -%}}
{{%- set coalesce_rules = {{
{rules}
}} %}}
with
{{%- for src in sources %}}
{{{{ src.alias }}}}_raw as (
    select
        {{{{ src.key_expr }}}} as parent_bk,
        {{%- for col in src.columns %}}
        {{%- if col.cast %}}
        nullif(trim(to_varchar({{{{ col.expr }}}})), '')::{{{{ col.cast }}}} as {{{{ col.tgt }}}},
        {{%- else %}}
        nullif(trim(to_varchar({{{{ col.expr }}}})), '') as {{{{ col.tgt }}}},
        {{%- endif %}}
        {{%- endfor %}}
        {{{{ src.ldts_column }}}} as ldts
    from {{{{ ref(src.model) }}}}
),
{{{{ src.alias }}}} as (
    select * from {{{{ src.alias }}}}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
),
{{%- endfor %}}
all_keys as (
    {{%- for src in sources %}}
    select parent_bk from {{{{ src.alias }}}}
    {{%- if not loop.last %}}
    union
    {{%- endif %}}
    {{%- endfor %}}
)
select
    ak.parent_bk,
{null_sql}    {{%- for col in output_columns %}}
    {{%- if coalesce_rules[col] | length == 1 %}}
    {{{{ coalesce_rules[col][0] }}}}.{{{{ col }}}} as {{{{ col }}}},
    {{%- else %}}
    coalesce({{% for a in coalesce_rules[col] %}}{{{{ a }}}}.{{{{ col }}}}{{% if not loop.last %}}, {{% endif %}}{{% endfor %}}) as {{{{ col }}}},
    {{%- endif %}}
    {{%- endfor %}}
    array_to_string(array_construct_compact(
        {{%- for src in sources %}}
        case when {{{{ src.alias }}}}.parent_bk is not null then '{{{{ src.source_tag }}}}' end{{% if not loop.last %}},{{% endif %}}
        {{%- endfor %}}
    ), ', ') as record_source,
    greatest_ignore_nulls({{% for src in sources %}}{{{{ src.alias }}}}.ldts{{% if not loop.last %}}, {{% endif %}}{{% endfor %}}) as load_datetime
from all_keys ak
{{%- for src in sources %}}
left join {{{{ src.alias }}}} on {{{{ src.alias }}}}.parent_bk = ak.parent_bk
{{%- endfor %}}
"""


def emit_stg2(sp, multi):
    lob, nm = sp['lob'], short(sp['sat'])
    k = sp['key']
    nkname = k.replace('_HKEY', '_NK')
    payload = sp['payload']
    cols_yaml = '\n'.join(f"      - '{c}'" for c in payload)
    if multi:
        return f"""{{{{ config(materialized='view') }}}}
-- stg2 for {nm.upper()}_{lob.upper()}: hashes {k} and HASHDIFF on the stitched row (stitch_{nm}_{lob}).
-- RECORD_SOURCE and LOAD_DATETIME come from the stitch; RECORD_SOURCE is not in the HASHDIFF.
{{%- set yaml_metadata -%}}
source_model: 'stitch_{nm}_{lob}'
hashed_columns:
  {k}: '{nkname}'
  HASHDIFF:
    is_hashdiff: true
    columns:
{cols_yaml}
derived_columns:
  DBT_RUN_TS: "{{{{ dbt_run_ts() }}}}"
  {nkname}: "'{sp['prefix']}|' || PARENT_BK"
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}}}
"""
    lf = sp['sources'][0]
    der = ['  DBT_RUN_TS: "{{ dbt_run_ts() }}"', f"  PARENT_BK: {json.dumps(lf['key_expr'])}", f"  {nkname}: {json.dumps(chr(39) + sp['prefix'] + '|' + chr(39) + ' || (' + lf['key_expr'] + ')')}"]
    have_t = {c['tgt'].upper() for c in lf['cols']}
    for c in lf['cols']:
        e = c['expr'] + (f"::{c['cast']}" if c['cast'] else '')
        der.append(f"  {c['tgt'].upper()}: {json.dumps(e)}")
    for c in payload:
        if c not in have_t:
            der.append(f"  {c}: \"cast(null as varchar)\"")
    der.append(f"  LOAD_DATETIME: {json.dumps(lf['ldts'])}")
    der.append(f"  RECORD_SOURCE: '!{lf['tag']}'")
    return f"""{{{{ config(materialized='view') }}}}
-- stg2 for {nm.upper()}_{lob.upper()}: single source ({lf['tag']}), so no stitch. stg1 -> stg2 -> lob sat.
-- Hashes {k} and HASHDIFF directly on the stg1 rows. Every row is passed on; automate_dv.sat keeps
-- only the rows whose HASHDIFF changed (per key, ordered by LOAD_DATETIME).
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{{%- set yaml_metadata -%}}
source_model: '{lf['model']}'
hashed_columns:
  {k}: '{nkname}'
  HASHDIFF:
    is_hashdiff: true
    columns:
{cols_yaml}
derived_columns:
{chr(10).join(der)}
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}}}
"""


def emit_lob_sat(sp, multi):
    lob, nm = sp['lob'], short(sp['sat'])
    pay = '\n'.join(f"  - '{c}'" for c in sp['payload'])
    how = 'on its intermediate stitch' if multi else 'directly on stg1, single source'
    return f"""{{{{ config(materialized='incremental') }}}}
-- AutomateDV sat for {nm.upper()}_{SAT_SFX[lob].upper()} ({LOBS[lob]['system'].title()} {LOBS[lob]['domain'].title()}). Loads this LOB's stg2 ({how}) only; nothing is merged with other LOBs here.
{{%- set yaml_metadata -%}}
source_model: 'stg2_{lob}__{nm}'
src_pk: '{sp['key']}'
src_extra_columns:
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
{pay}
src_ldts: 'LOAD_DATETIME'
src_source: 'RECORD_SOURCE'
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}}}
"""


def emit_vault_stitch(sat, sps):
    nm = short(sat)
    key = sps[0]['key']
    base = key.replace('_HKEY', '')
    payload = sorted({c for sp in sps for c in sp['payload']})
    plist = ',\n'.join(f"    '{c}'" for c in payload)
    srcs = ',\n'.join("    {'model': '%s_%s', 'system': '%s', 'columns': [%s]}" % (
        sat, SAT_SFX[sp['lob']], LOBS[sp['lob']]['system'], ', '.join(f"'{c}'" for c in sp['payload'])) for sp in sps)
    systems = sorted({LOBS[sp['lob']]['system'] for sp in sps})
    lobs_by_sys = '\n'.join("--       %-8s= %s" % (s, ', '.join(f"{sat}_{SAT_SFX[sp['lob']]}" for sp in sps if LOBS[sp['lob']]['system'] == s)) for s in ['OPUS', 'MAXIMUS'] if s in systems)
    return f"""{{{{ config(materialized='view') }}}}
-- RAW VAULT STITCH for the merged {sat.upper()}, {base} grain, one row per {key} PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per {key} (read in full every run).
--   * Coalesce happens ONLY within the same system:
{lobs_by_sys}
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * {base}_SYSTEM_HKEY = hash({key}, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. {key} is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{{%- set payload = [
{plist}
] -%}}
{{%- set sources = [
{srcs}
] %}}
with
{{%- for s in sources %}}
src_{{{{ loop.index }}}} as (
    select
        {key},
        '{{{{ s.system }}}}' as SOURCE_SYSTEM,
        {{%- for c in payload %}}
        {{%- if c in s.columns %}}
        {{{{ c }}}},
        {{%- else %}}
        cast(null as varchar) as {{{{ c }}}},
        {{%- endif %}}
        {{%- endfor %}}
        LOAD_DATETIME,
        {{{{ loop.index }}}} as SOURCE_RANK
    from {{{{ ref(s.model) }}}}
    qualify row_number() over (partition by {key} order by LOAD_DATETIME desc) = 1
),
{{%- endfor %}}
unioned as (
    {{%- for s in sources %}}
    select * from src_{{{{ loop.index }}}}
    {{%- if not loop.last %}}
    union all
    {{%- endif %}}
    {{%- endfor %}}
),
stitched as (
    select
        {key},
        SOURCE_SYSTEM,
        {{%- for c in payload %}}
        first_value({{{{ c }}}}) ignore nulls over (
            partition by {key}, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{{{ c }}}},
        {{%- endfor %}}
        max(LOAD_DATETIME) over (partition by {key}, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by {key}, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{{{ automate_dv.hash(columns=['{key}', 'SOURCE_SYSTEM'], alias='{base}_SYSTEM_HKEY') }}}},
    {key},
    SOURCE_SYSTEM,
    {{%- for c in payload %}}
    {{{{ c }}}},
    {{%- endfor %}}
    {{{{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }}}},
    LOAD_DATETIME,
    {{{{ dbt_run_ts() }}}} as DBT_RUN_TS
from one_row_per_system
""", payload


def emit_vault_sat(sat, sps, payload):
    nm = short(sat)
    key = sps[0]['key']
    base = key.replace('_HKEY', '')
    pay = '\n'.join(f"  - '{c}'" for c in payload)
    return f"""{{{{ config(materialized='incremental') }}}}
-- Merged {sat.upper()}: one active row per {key} per system (OPUS / MAXIMUS).
-- Standard AutomateDV sat keyed on {base}_SYSTEM_HKEY = hash({key}, SOURCE_SYSTEM): each system row
-- has its own history, so a change in one system never re-inserts the other system's row.
-- SOURCE_SYSTEM is the record source column (no RECORD_SOURCE column). {key} is kept as an extra
-- column for joins to the parent. Loads stitch_{nm}, which coalesces within each system.
{{%- set yaml_metadata -%}}
source_model: 'stitch_{nm}'
src_pk: '{base}_SYSTEM_HKEY'
src_extra_columns:
  - '{key}'
  - 'DBT_RUN_TS'
src_hashdiff: 'HASHDIFF'
src_payload:
{pay}
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.sat(src_pk=metadata_dict['src_pk'],
                    src_hashdiff=metadata_dict['src_hashdiff'],
                    src_payload=metadata_dict['src_payload'],
                    src_extra_columns=metadata_dict['src_extra_columns'],
                    src_ldts=metadata_dict['src_ldts'],
                    src_source=metadata_dict['src_source'],
                    source_model=metadata_dict['source_model']) }}}}
"""


def build(sat, aug_by_lob=None, only_lobs=None):
    sps = []
    for lob in LOBS:
        if only_lobs is not None and lob not in only_lobs:
            continue
        sp = get_sp(lob, sat, (aug_by_lob or {}).get(lob))
        if sp and sp['sources']:
            sps.append(sp)
    files = {}
    for sp in sps:
        lob, nm = sp['lob'], short(sp['sat'])
        multi = len(sp['sources']) > 1
        d = LOBS[lob]
        stg2_dir = f"intermediate/stage_2/{d['sysdir']}/{d['domain']}"
        files[f"{stg2_dir}/stg2_{lob}__{nm}.sql"] = emit_stg2(sp, multi)
        if multi:
            files[f"intermediate/stitch/{d['domain']}/stitch_{nm}_{lob}.sql"] = emit_stitch_lob(sp)
        files[f"intermediate/lob_sats/{d['domain']}/{sat}_{SAT_SFX[lob]}.sql"] = emit_lob_sat(sp, multi)
    if sps:
        keys = {sp['key'] for sp in sps}
        if len(keys) > 1:
            warn(f'{sat}: LOB keys differ {keys}; merged sat uses first')
        vs, payload = emit_vault_stitch(sat, sps)
        files[f"raw_vault/stitch/stitch_{short(sat)}.sql"] = vs
        files[f"raw_vault/satellites/{sat}.sql"] = emit_vault_sat(sat, sps, payload)
    return sps, files


if __name__ == '__main__':
    sat = sys.argv[1]
    sps, files = build(sat)
    for w in WARN:
        print('WARN', w)
    if '--write' in sys.argv:
        for rel, txt in files.items():
            p = f'{V2}/{newrel(rel)}'
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'w').write(txt)
            print('wrote', rel)
    else:
        for rel in files:
            print('would write', rel)
