"""Variant-aware stitches for sat_common_contact / sat_common_address.  Usage: python3 genv.py <sat> [--write]"""
import os
import sys

import gen
from gen import LOBS, SAT_SFX, VARIANT_CFG, V2, clean, short


def vexpr(c):
    if c['kind'] == 'vobj':
        a = c['args']
        return f"iff(array_size(object_keys(object_construct({a}))) = 0, null, object_construct_keep_null({a}))"
    if c['kind'] == 'vraw':
        return f"to_variant({c['expr']})"
    return f"to_variant({clean(c['expr'])})"


def have_variant(srcs, vc):
    return any(c['tgt'] == vc and c['kind'] != 'plain' for s in srcs for c in s['cols'])


def emit_stitch_lob_variant(sp):
    lob, nm = sp['lob'], short(sp['sat'])
    srcs = sp['sources']
    vcols = [c.lower() for c in sp['payload'] if have_variant(srcs, c.lower())]
    plain = [c.lower() for c in sp['payload'] if c.lower() not in vcols]
    ctes = []
    for s in srcs:
        a = s['alias']
        sel = [f"        {s['key_expr']} as parent_bk"]
        for c in s['cols']:
            if c['kind'] == 'plain':
                e = clean(c['expr']) + (f"::{c['cast']}" if c.get('cast') else '')
                sel.append(f"        {e} as {c['tgt']}")
            else:
                sel.append(f"        {vexpr(c)} as {c['tgt']}__v")
        sel.append(f"        {s['ldts']} as ldts")
        ktag = s.get('ktag') or f"'{s['tag']}'"
        sel.append(f"        {ktag} as ktag")
        ctes.append(f"{a}_raw as (\n    select\n" + ',\n'.join(sel) + f"\n    from {{{{ ref('{s['model']}') }}}}\n)")
        pcols = [c['tgt'] for c in s['cols'] if c['kind'] == 'plain']
        if s.get('instance'):
            body = ',\n'.join([f"        max({c}) as {c}" for c in pcols] + ["        max(ldts) as ldts"])
            ctes.append(f"{a} as (\n    select\n        parent_bk,\n{body}\n    from {a}_raw\n    where parent_bk is not null\n    group by parent_bk\n)")
        else:
            ctes.append(f"{a} as (\n    select parent_bk" + ''.join(f", {c}" for c in pcols) + f", ldts\n    from {a}_raw\n    where parent_bk is not null\n    qualify row_number() over (partition by parent_bk order by ldts desc) = 1\n)")
    ctes.append("all_keys as (\n" + '\n    union\n'.join(f"    select parent_bk from {s['alias']}" for s in srcs) + "\n)")
    for vc in vcols:
        parts = [f"    select parent_bk, ktag, {vc}__v as v, ldts from {s['alias']}_raw\n    where parent_bk is not null and {vc}__v is not null"
                 for s in srcs if any(c['tgt'] == vc and c['kind'] != 'plain' for c in s['cols'])]
        ctes.append(f"v_{vc}_rows as (\n" + '\n    union all\n'.join(parts) + "\n)")
        ctes.append(f"v_{vc} as (\n    select parent_bk, object_agg(ktag, v) as {vc}\n    from (\n        select * from v_{vc}_rows\n        qualify row_number() over (partition by parent_bk, ktag order by ldts desc) = 1\n    )\n    group by parent_bk\n)")
    out = ["    ak.parent_bk"]
    for c in plain:
        al = [s['alias'] for s in srcs if any(x['tgt'] == c and x['kind'] == 'plain' for x in s['cols'])]
        if not al:
            continue
        out.append(f"    {al[0]}.{c} as {c}" if len(al) == 1 else "    coalesce(" + ', '.join(f"{a}.{c}" for a in al) + f") as {c}")
    for c in plain:
        if not any(x['tgt'] == c and x['kind'] == 'plain' for s in srcs for x in s['cols']):
            out.append(f"    cast(null as varchar) as {c}")
    for vc in vcols:
        out.append(f"    v_{vc}.{vc}::variant as {vc}")
    for c in [c.lower() for c in sp['payload'] if c in sp['variants'] and c.lower() not in vcols]:
        out.append(f"    cast(null as variant) as {c}")
    tags = ',\n'.join(f"        case when {s['alias']}.parent_bk is not null then '{s['tag']}' end" for s in srcs)
    out.append("    array_to_string(array_distinct(array_construct_compact(\n" + tags + "\n    )), ', ') as record_source")
    out.append("    greatest_ignore_nulls(" + ', '.join(f"{s['alias']}.ldts" for s in srcs) + ") as load_datetime")
    joins = ''.join(f"left join {s['alias']} on {s['alias']}.parent_bk = ak.parent_bk\n" for s in srcs) + ''.join(f"left join v_{vc} on v_{vc}.parent_bk = ak.parent_bk\n" for vc in vcols)
    hdr = f"""{{{{ config(materialized='view') }}}}
-- INTERMEDIATE STITCH for {nm.upper()} ({LOBS[lob]['system'].title()} {LOBS[lob]['domain'].title()}), {sp['key'].replace('_HKEY','')} grain, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * plain columns: each source gives its LATEST row per key (instance sources, i.e. the unpivots, are aggregated over all
--     their rows with max()); output = COALESCE over the aliases in source order (first = top priority = the old union / satfeed order);
--   * variant columns ({', '.join(c.upper() for c in vcols)}): one object per key built with OBJECT_AGG(ktag, value). ktag = the
--     source TABLE name (no LOB prefix); for the unpivot sources it is <table>_<CONTACT_POINT_TYPE>, as in the old satfeed.
--     The value is the JSON object of source columns (OBJECT_CONSTRUCT_KEEP_NULL) or the plain value; a source with no value
--     for the key is left out. Objects of all sources are merged per key. The variant columns are part of the hashdiff and are cast to VARIANT.
--   * record_source = source TABLE NAME(S) of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp).
-- Output feeds stg2_{lob}__{nm}, the single source_model of {sp['sat']}_{SAT_SFX[lob]}.
with
"""
    return hdr + ',\n'.join(ctes) + "\nselect\n" + ',\n'.join(out) + "\nfrom all_keys ak\n" + joins


def emit_vault_stitch_variant(sat, sps):
    key = sps[0]['key']
    base = key.replace('_HKEY', '')
    payload = sorted({c for sp in sps for c in sp['payload']})
    variants = sorted({v for sp in sps for v in sp['variants']} | ({'ADDRESS'} if sat == 'sat_common_address' else set()))
    plain = [c for c in payload if c not in variants]
    srcs = [(f"{sat}_{SAT_SFX[sp['lob']]}", LOBS[sp['lob']]['system'], set(sp['payload'])) for sp in sps]
    cte = []
    for i, (m, sysn, cols) in enumerate(srcs, 1):
        sel = [f"        {key}", f"        '{sysn}' as SOURCE_SYSTEM"]
        for c in payload:
            sel.append(f"        {c}" if c in cols else f"        cast(null as {'variant' if c in variants else 'varchar'}) as {c}")
        sel += ["        LOAD_DATETIME", f"        {i} as SOURCE_RANK"]
        cte.append(f"src_{i} as (\n    select\n" + ',\n'.join(sel) + f"\n    from {{{{ ref('{m}') }}}}\n    qualify row_number() over (partition by {key} order by LOAD_DATETIME desc) = 1\n)")
    cte.append("unioned as (\n" + '\n    union all\n'.join(f"    select * from src_{i}" for i in range(1, len(srcs) + 1)) + "\n)")
    st = [f"        {key}", "        SOURCE_SYSTEM"]
    for c in plain:
        st.append(f"        first_value({c}) ignore nulls over (\n            partition by {key}, SOURCE_SYSTEM order by SOURCE_RANK\n            rows between unbounded preceding and unbounded following\n        ) as {c}")
    st += [f"        max(LOAD_DATETIME) over (partition by {key}, SOURCE_SYSTEM) as LOAD_DATETIME", "        SOURCE_RANK"]
    cte.append("stitched as (\n    select\n" + ',\n'.join(st) + "\n    from unioned\n)")
    cte.append(f"one_row_per_system as (\n    select * from stitched\n    qualify row_number() over (partition by {key}, SOURCE_SYSTEM order by SOURCE_RANK) = 1\n)")
    for v in variants:
        cte.append(f"v_{v} as (\n    select {key}, SOURCE_SYSTEM, object_agg(k, val) as {v}\n    from (\n        select u.{key}, u.SOURCE_SYSTEM, f.key::varchar as k, f.value as val\n        from unioned u, lateral flatten(input => u.{v}) f\n        qualify row_number() over (partition by u.{key}, u.SOURCE_SYSTEM, f.key order by u.SOURCE_RANK) = 1\n    )\n    group by {key}, SOURCE_SYSTEM\n)")
    sel = [f"        o.{key}", "        o.SOURCE_SYSTEM"] + [f"        o.{c}" for c in plain]
    sel += [f"        v_{v}.{v}::variant as {v}" for v in variants] + ["        o.LOAD_DATETIME"]
    joins = ''.join(f"    left join v_{v} on v_{v}.{key} = o.{key} and v_{v}.SOURCE_SYSTEM = o.SOURCE_SYSTEM\n" for v in variants)
    cte.append("joined as (\n    select\n" + ',\n'.join(sel) + "\n    from one_row_per_system o\n" + joins + ")")
    bysys = '\n'.join("--       %-8s= %s" % (s, ', '.join(m for m, sy, _ in srcs if sy == s)) for s in ('OPUS', 'MAXIMUS') if any(sy == s for _, sy, _ in srcs))
    hdr = f"""{{{{ config(materialized='view') }}}}
-- RAW VAULT STITCH for the merged {sat.upper()}, {base} grain, one row per {key} PER SYSTEM, with VARIANT columns.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per {key} (read in full every run).
--   * Coalesce happens ONLY within the same system:
{bysys}
--     plain columns: first non-null in src_n order (= old union order); Opus and Maximus values are NEVER mixed.
--     variant columns ({', '.join(variants)}): the per-source objects of the LOB sats of the same system are MERGED
--     (flatten + object_agg); a source with no values is left out.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--   * {base}_SYSTEM_HKEY = hash({key}, SOURCE_SYSTEM) is the merged sat's key; {key} is kept for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of that system, never current_timestamp.
--   * The variant columns are part of the HASHDIFF.
{{%- set payload = {payload!r} %}}
with
"""
    final = f"""select
    {{{{ automate_dv.hash(columns=['{key}', 'SOURCE_SYSTEM'], alias='{base}_SYSTEM_HKEY') }}}},
    {key},
    SOURCE_SYSTEM,
    {{%- for c in payload %}}
    {{{{ c }}}},
    {{%- endfor %}}
    {{{{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }}}},
    LOAD_DATETIME,
    {{{{ dbt_run_ts() }}}} as DBT_RUN_TS
from joined
"""
    return hdr + ',\n'.join(cte) + "\n" + final, payload


def merge_aliases(sp):
    groups = {}
    order = []
    for s in sp['sources']:
        k = (s['model'], s['key_expr'], s['ldts'], s['tag'], bool(s.get('instance')))
        if k not in groups:
            groups[k] = dict(s, cols=list(s['cols']))
            order.append(k)
        else:
            have = {c['tgt'] for c in groups[k]['cols']}
            groups[k]['cols'] += [c for c in s['cols'] if c['tgt'] not in have]
    srcs = [groups[k] for k in order]
    for i, s in enumerate(srcs):
        s['alias'] = f't{i}'
    sp['sources'] = srcs


def build(sat, aug_by_lob=None, only_lobs=None):
    sps = []
    for lob in LOBS:
        if only_lobs is not None and lob not in only_lobs:
            continue
        sp = gen.get_sp(lob, sat, (aug_by_lob or {}).get(lob))
        if sp and sp['sources']:
            merge_aliases(sp)
            sps.append(sp)
    files = {}
    for sp in sps:
        lob, nm = sp['lob'], short(sp['sat'])
        d = LOBS[lob]
        files[f"intermediate/stage_2/{d['sysdir']}/{d['domain']}/stg2_{lob}__{nm}.sql"] = gen.emit_stg2(sp, True)
        files[f"intermediate/stitch/{d['domain']}/stitch_{nm}_{lob}.sql"] = emit_stitch_lob_variant(sp)
        files[f"intermediate/lob_sats/{d['domain']}/{sat}_{SAT_SFX[lob]}.sql"] = gen.emit_lob_sat(sp, True)
    vs, payload = emit_vault_stitch_variant(sat, sps)
    files[f"raw_vault/stitch/stitch_{short(sat)}.sql"] = vs
    files[f"raw_vault/satellites/{sat}.sql"] = gen.emit_vault_sat(sat, sps, payload)
    return sps, files


if __name__ == '__main__':
    sat = sys.argv[1]
    sps, files = build(sat)
    for w in gen.WARN:
        print('WARN', w)
    for rel, txt in files.items():
        if '--write' in sys.argv:
            p = f'{V2}/{gen.newrel(rel)}'
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'w').write(txt)
            print('wrote', rel)
        else:
            print('would write', rel)
