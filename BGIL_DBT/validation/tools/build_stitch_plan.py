"""Add a STITCH_PLAN sheet to validation/SAT_ANALYSIS_ALL_LOBS.xlsx.

One row per (LOB, stitch group). A stitch group = flagged satellites (issue 2) of the same LOB
that share the same set of base staging tables and the same PK -> they can share one stitch,
like opus_partner's stitch_shared__common_admin_geography_common_geo serves 2 sats.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

import openpyxl
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

sys.path.insert(0, str(Path(__file__).parent))
from build_sat_analysis_all_lobs import (ROOT, LOBS, META, parse_meta, read, find_model,  # noqa: E402
                                         analyse)

XLSX = ROOT / "validation" / "SAT_ANALYSIS_ALL_LOBS.xlsx"
REF = re.compile(r"ref\(\s*'([^']+)'\s*\)")


def stg_of(proj, model):
    """Underlying staging table behind a stg2 model (follows source_model)."""
    f = find_model(proj, model)
    if not f:
        return model, False
    meta = parse_meta(read(f))
    src = meta.get("source_model")
    if isinstance(src, str):
        return src, src.startswith("stitch_")
    return model, False


def feed_branches(proj, feed):
    """[(stg2_model, pk_expression)] per union branch of a satfeed; pk = first selected column."""
    f = find_model(proj, feed)
    if not f:
        return []
    body = re.sub(r"--[^\n]*", "", read(f))
    out = []
    for part in re.split(r"\bunion\s+all\b|\bunion\b", body, flags=re.I):
        r = REF.search(part)
        sel = re.search(r"select\s+(.*?)(?:,|\bfrom\b)", part, re.S | re.I)
        if r:
            out.append((r.group(1), " ".join(sel.group(1).split()) if sel else ""))
    return out


def users_of(proj, model):
    """Sat / satfeed models in the project that reference `model` (to decide if it can be dropped)."""
    res = set()
    for f in (ROOT / proj / "models").rglob("*.sql"):
        if f.stem != model and f"'{model}'" in read(f):
            res.add(f.stem)
    return res


def main():
    wb = openpyxl.load_workbook(XLSX)
    rows = wb["SAT_ANALYSIS"]
    flagged = defaultdict(list)  # lob -> [(sat, file, info)]
    for r in rows.iter_rows(min_row=2, values_only=True):
        r = r[1:]  # skip DONE column
        if r[2] == "YES" and r[4] and "Need to use stitch" in r[4]:
            flagged[r[1]].append(r)
    projmap = dict(LOBS)
    out = []
    for lob, items in flagged.items():
        proj = projmap[lob]
        groups = defaultdict(list)
        for r in items:
            sat, srcs, f = r[0], [s.strip() for s in (r[8] or "").split(",")], r[10]
            meta = parse_meta(read(ROOT / f))
            pk = str(meta.get("src_pk", "")).upper()
            kind = "satfeed" if any(s.startswith("satfeed") for s in srcs) else "stg2"
            stg2s, branches, base, stitched = [], [], set(), False
            if kind == "satfeed":
                for s in srcs:
                    for st2, pkx in feed_branches(proj, s):
                        stg2s.append(st2)
                        branches.append((st2, pkx))
            else:
                stg2s = srcs
            for s2 in stg2s:
                b, already = stg_of(proj, s2)
                base.add(b)
                stitched |= already
            multi_role = kind == "satfeed" and len(branches) > len(set(stg2s))
            groups[(pk, kind, frozenset(base))].append(dict(
                sat=sat, srcs=srcs, stg2s=sorted(set(stg2s)), branches=len(branches) or len(stg2s),
                common=r[6], total=r[5], cols=r[9], multi_role=multi_role, layer=r[7],
                macro=r[3]))
        for (pk, kind, base), sats in sorted(groups.items(), key=lambda kv: kv[1][0]["sat"]):
            names = sorted(s["sat"] for s in sats)
            stg2s = sorted({x for s in sats for x in s["stg2s"]})
            feeds = sorted({x for s in sats for x in s["srcs"] if x.startswith("satfeed")})
            stitch_name = "stitch_" + "__".join(n.replace("sat_", "", 1) for n in names[:2]) + \
                ("_etc" if len(names) > 2 else "")
            multi_role = any(s["multi_role"] for s in sats)
            # drop candidates: models only used by flagged sats of this group
            drop, keep = [], []
            group_users = set(names) | set(feeds)
            for m in stg2s + feeds:
                u = users_of(proj, m) - group_users
                (keep if u else drop).append(m if not u else f"{m} (also used by {', '.join(sorted(u)[:4])}{'...' if len(u) > 4 else ''})")
            if kind == "satfeed":
                option = ("Option 2 (recommended): stitch_<name> over the base stg tables -> new stg2_<name> "
                          "(hash/derive) -> sat reads ONE stg2 via sat_multi_source. Retire the satfeed union.")
                where = f"Replace satfeed {', '.join(feeds)} (union all of {sats[0]['branches']} feeder(s))"
            else:
                option = ("Option 2 (recommended, matches opus_partner pattern stg_ -> stitch_ -> stg2_ -> sat): "
                          "stitch_<name> over the base stg tables -> new stg2_<name> -> sat. "
                          "Option 1 (fallback): stitch over the existing stg2s, only if they share an identical key and hashdiff layout.")
                where = f"Replace {len(stg2s)} stg2 inputs in the sat source_model list"
            notes = []
            if multi_role:
                notes.append("Several feeders come from the SAME table with different role keys (e.g. LOCATION_HKEY__X). "
                             "These are different PKs, not duplicates: stitch per role key (or unpivot first) and do not coalesce across roles.")
            if len(base) < len(stg2s):
                notes.append("Some stg2s share one base table; keep one stitch source per base table.")
            if any(b.startswith("stitch_") for b in base):
                option = ("Each stg2 already sits on its own stitch_ model, but the sat unions them. Merge the existing stitches "
                          "into ONE stitch (add the tables as extra sources with coalesce rules) -> one stg2 -> sat.")
                notes.append("Base inputs are already stitch models; extend/merge them instead of adding a new layer.")
            if keep:
                notes.append("Old stg2 stays: other models (hubfeed/link/audit/hub) still read it. Add a NEW per-stitch stg2 and repoint only the sat; "
                             "drop old stg2 only after the other users are repointed.")
            notes.append("Coalesce priority between base tables (which source wins per column) is a business decision.")
            if any("already" in n for n in notes):
                pass
            out.append([
                lob, ", ".join(names), len(names), pk, kind.upper() + " UNION" if kind == "satfeed" else "STG2 LIST",
                where, ", ".join(sorted(base)), len(base), ", ".join(stg2s),
                stitch_name, option, "; ".join(drop) or None, "; ".join(keep) or None,
                max((s["common"] or 0) for s in sats), " | ".join(notes)])
    hdr = ["LOB", "SATELLITES SHARING THIS STITCH", "SAT COUNT", "GRAIN (PK)", "CURRENT PATTERN",
           "WHERE TO CHANGE", "BASE STG TABLES TO STITCH", "BASE TABLE COUNT", "CURRENT STG2 INPUTS",
           "PROPOSED STITCH MODEL", "SUGGESTION", "STG2 / SATFEED CAN BE DROPPED", "KEEP (USED ELSEWHERE)",
           "MAX COMMON COLUMNS", "NOTES"]
    if "STITCH_PLAN" in wb.sheetnames:
        del wb["STITCH_PLAN"]
    ws = wb.create_sheet("STITCH_PLAN")
    ws.append(hdr)
    for r in sorted(out, key=lambda x: ([l for l, _ in LOBS].index(x[0]), x[1])):
        ws.append(r)
    for c in ws[1]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="375623")
    for row in ws.iter_rows(min_row=2):
        for c in row:
            c.alignment = Alignment(vertical="top", wrap_text=True)
    for i, w in enumerate([18, 40, 8, 22, 14, 40, 50, 9, 50, 40, 60, 50, 45, 10, 70], 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions
    wb.save(XLSX)
    print(len(out), "stitch groups")
    by = defaultdict(lambda: [0, 0])
    for r in out:
        by[r[0]][0] += 1
        by[r[0]][1] += r[2]
    for k, v in by.items():
        print(k, "groups", v[0], "sats", v[1])


if __name__ == "__main__":
    main()
