"""Build validation/SAT_ANALYSIS_ALL_LOBS.xlsx for the 4 partner/travel LOB projects.

Issue 1: satellite built with automate_dv.sat / automate_dv.ma_sat (must be custom sat_multi_source / ma_sat_multi_source).
Issue 2: more than one table feeds the same satellite and the same column comes from >1 of them
         (list of source models, or a satfeed 'union all'). Needs stitch so one PK has one row per source.
"""
import re
from pathlib import Path
import yaml
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

ROOT = Path(__file__).resolve().parents[2]
LOBS = [
    ("OPUS PARTNER", "opus_partner_dv_dbt"),
    ("MAXIMUS PARTNER", "maximus_partner_dv_dbt"),
    ("OPUS TRAVEL", "opus_travel_dv_dbt"),
    ("MAXIMUS TRAVEL", "maximus_travel_dv_dbt"),
    ("OPUS HEALTH", "opus_health_dv_dbt"),
    ("MAXIMUS HEALTH", "maximus_health_dv_dbt"),  # no project in repo -> all NO
    ("OPUS MOTOR", "opus_motor_dv_dbt"),
    ("MAXIMUS MOTOR", "maximus_motor_dv_dbt"),
]
META = {"HASHDIFF", "LOAD_DATETIME", "RECORD_SOURCE", "DBT_RUN_TS", "EFFECTIVE_FROM"}
MACRO_RE = re.compile(
    r"(automate_dv\.ma_sat|automate_dv\.sat|automatedv\.sat|ma_sat_multi_source|sat_multi_source)\s*\(")


def read(p):
    return p.read_text(errors="ignore")


def parse_meta(txt):
    m = re.search(r"yaml_metadata\s*-?%\}(.*?)\{%-?\s*endset", txt, re.S)
    if not m:
        return {}
    try:
        return yaml.safe_load(m.group(1)) or {}
    except Exception:
        return {}


def parse_column_map(txt):
    m = re.search(r"src_column_map\s*=\s*\{(.*?)\}\s*\)", txt, re.S)
    if not m:
        return None
    out = {}
    for k, v in re.findall(r"'([^']+)'\s*:\s*\[(.*?)\]", m.group(1), re.S):
        out[k] = re.findall(r"'([^']+)'", v)
    return out or None


def find_model(proj, name):
    hits = list((ROOT / proj / "models").rglob(name + ".sql"))
    return hits[0] if hits else None


def feed_branches(txt):
    """Return list of sets of non-null columns per union branch of a satfeed."""
    body = re.sub(r"--[^\n]*", "", txt)
    parts = re.split(r"\bunion\s+all\b|\bunion\b", body, flags=re.I)
    res = []
    for part in parts:
        m = re.search(r"select(.*?)\bfrom\b", part, re.S | re.I)
        if not m:
            continue
        cols = set()
        # split on commas not inside parentheses
        depth, cur, items = 0, "", []
        for ch in m.group(1):
            depth += ch == "("
            depth -= ch == ")"
            if ch == "," and depth == 0:
                items.append(cur)
                cur = ""
            else:
                cur += ch
        items.append(cur)
        for it in items:
            it = it.strip()
            if not it:
                continue
            am = re.search(r"\bas\s+(\w+)\s*$", it, re.I)
            name = (am.group(1) if am else it.split(".")[-1].split()[-1]).upper()
            expr = it[: am.start()].strip() if am else it
            if re.fullmatch(r"(cast\s*\(\s*)?null.*", expr, re.I | re.S):
                continue  # null-padded, not really sourced here
            cols.add(name)
        res.append(cols)
    return res


def analyse(proj, f):
    txt = read(f)
    nocomment = re.sub(r"--[^\n]*", "", txt)
    mm = MACRO_RE.search(nocomment)
    macro_raw = mm.group(1) if mm else None
    meta = parse_meta(txt)
    payload = [str(c).upper() for c in (meta.get("src_payload") or [])]
    sm = meta.get("source_model")
    sources = [sm] if isinstance(sm, str) else list(sm or [])
    cmap = parse_column_map(nocomment)
    issues, common_cols = [], []
    if macro_raw in ("automate_dv.sat", "automatedv.sat"):
        macro = "automatedv.sat"
        issues.append("need to change into custom macro : sat_multi_source")
    elif macro_raw == "automate_dv.ma_sat":
        macro = "automatedv.ma_sat"
        issues.append("need to change into custom macro : ma_sat_multi_source")
    elif macro_raw:
        macro = "custom: " + macro_raw
    else:
        macro = "UNKNOWN"
        issues.append("macro not detected - check manually")
    pk_cols = {str(meta.get("src_pk", "")).upper()}
    pk_cols |= {str(c).upper() for c in (meta.get("src_cdk") or [])}
    stitched = []
    src_note = ""
    # A) list of source models passed to the custom macro -> union
    if len(sources) > 1:
        if cmap:
            cnt = {}
            for s in sources:
                for c in set(x.upper() for x in cmap.get(s, [])):
                    cnt[c] = cnt.get(c, 0) + 1
            common_cols = sorted(c for c, n in cnt.items() if n > 1)
        else:
            common_cols = sorted(payload)
        if common_cols:
            issues.append(
                f"Need to use stitch, currently passing {len(sources)} source models as union into sat "
                f"because of common columns")
        else:
            issues.append(
                f"REVIEW: {len(sources)} source models unioned into sat but no common column "
                f"(each column from one table); confirm PK/record_source is not duplicated")
    # B) single source model that is a satfeed with union all
    for s in sources:
        sf = find_model(proj, s)
        if not sf:
            continue
        stxt = read(sf)
        if re.search(r"ref\(\s*'stitch_", stxt):
            stitched.append(s)
        body = re.sub(r"--[^\n]*", "", stxt).lower()
        is_stitch_feed = "left join" in body and "coalesce(" in body and "union all" not in body
        if s.startswith("satfeed") and not is_stitch_feed:
            br = feed_branches(stxt)
            if len(br) > 1:
                cnt = {}
                for b in br:
                    for c in b - META - pk_cols:
                        cnt[c] = cnt.get(c, 0) + 1
                cc = sorted(c for c, n in cnt.items() if n > 1)
                common_cols = sorted(set(common_cols) | set(cc))
                if cc:
                    issues.append(
                        f"Need to use stitch, currently using satfeed as union all of {len(br)} feeders "
                        f"into sat because of common columns")
                else:
                    issues.append(
                        f"REVIEW: satfeed unions {len(br)} feeders but no common column")
    if len(sources) > 1 or any(s.startswith("satfeed") for s in sources):
        src_note = ""
    if not issues:
        issues.append("no issue")
    return dict(
        macro=macro, sources=sources, stitched=bool(stitched) and len(stitched) == len(sources),
        total=len(payload), common=len(common_cols), common_cols=common_cols,
        issue="; ".join(f"{i+1}) {x}" for i, x in enumerate(issues)) if len(issues) > 1 or issues[0] != "no issue"
        else "no issue",
        has_issue=issues != ["no issue"],
        rel=str(f.relative_to(ROOT)),
    )


DONE_FILE = Path(__file__).with_name("sat_analysis_done.json")
SNAPSHOT_FILE = Path(__file__).with_name("sat_analysis_snapshot.json")
REMARKS_FILE = Path(__file__).with_name("sat_analysis_remarks.json")


def main():
    import json
    done = json.loads(DONE_FILE.read_text()) if DONE_FILE.exists() else {}
    remarks = json.loads(REMARKS_FILE.read_text()) if REMARKS_FILE.exists() else {}
    snap = json.loads(SNAPSHOT_FILE.read_text()) if SNAPSHOT_FILE.exists() else {}
    data = {}  # (layer, sat) -> {lob: info}
    for lob, proj in LOBS:
        if not (ROOT / proj).exists():
            continue
        for f in sorted((ROOT / proj / "models" / "raw_vault").rglob("satellites/*.sql")):
            layer = "standard" if "/standard/" in str(f) else "augmented"
            info = analyse(proj, f)
            key = f"{lob}|{layer}|{f.stem}"
            if f.stem in done.get(lob, {}) and key in snap:
                info = snap[key]          # keep the original finding visible
            else:
                snap[key] = info
            data.setdefault((layer, f.stem), {})[lob] = info
    SNAPSHOT_FILE.write_text(json.dumps(snap, indent=1, sort_keys=True))
    # Satellites deleted from every LOB but still worth showing: remark starts with 'Removed from'.
    for _lob, _d in remarks.items():
        if _lob.startswith("_"):
            continue
        for _sat, _txt in _d.items():
            if str(_txt).startswith("Removed from"):
                _layer = "augmented" if "sat_aug" in _sat else "standard"
                data.setdefault((_layer, _sat), {})
    rows = []
    for (layer, sat) in sorted(data, key=lambda k: (k[0] != "standard", k[1])):
        for lob, _ in LOBS:
            i = data[(layer, sat)].get(lob)
            if not i:
                rows.append([None, sat, lob, "NO", None, None, None, None, layer, None, None, None, None, remarks.get(lob, {}).get(sat)])
            else:
                note = done.get(lob, {}).get(sat)
                rows.append(["DONE" if note else None, sat, lob, "YES", i["macro"], i["issue"], i["total"],
                             i["common"] if i["common"] else None, layer,
                             ", ".join(i["sources"]), ", ".join(i["common_cols"]) or None, i["rel"], note, remarks.get(lob, {}).get(sat)])
    hdr = ["DONE", "SAT_NAME", "SOURCE", "FOUND", "MACRO", "ISSUE", "TOTAL COLUMNS COUNT",
           "COMMON COLUMNS UNDER UNION COUNT", "LAYER", "SOURCE MODEL(S)", "COMMON COLUMNS", "FILE", "DONE NOTE", "REMARKS"]
    wb = Workbook()
    ws = wb.active
    ws.title = "SAT_ANALYSIS"
    ws.append(hdr)
    for r in rows:
        ws.append(r)
    red = PatternFill("solid", fgColor="F8CBAD")
    amber = PatternFill("solid", fgColor="FFE699")
    for c in ws[1]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="305496")
    green = PatternFill("solid", fgColor="C6EFCE")
    for row in ws.iter_rows(min_row=2):
        issue = row[5].value or ""
        if row[0].value == "DONE":
            for c in row:
                c.fill = green
        elif row[3].value == "YES" and issue and issue != "no issue":
            fill = amber if issue.count("REVIEW") and "Need to use stitch" not in issue \
                and "need to change" not in issue else red
            row[5].fill = fill
        for c in row:
            c.alignment = Alignment(vertical="top", wrap_text=c.column in (6, 10, 11, 13, 14))
    for i, w in enumerate([8, 46, 18, 8, 20, 70, 14, 16, 11, 60, 50, 70, 50], 1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions

    # Summary sheet
    s = wb.create_sheet("SUMMARY")
    s.append(["LOB", "SATS FOUND", "AUTOMATEDV SAT/MA_SAT (issue 1)", "UNION / STITCH NEEDED (issue 2)",
              "REVIEW ONLY", "NO ISSUE", "DONE"])
    for lob, _ in LOBS:
        lr = [r for r in rows if r[2] == lob and r[3] == "YES"]
        a1 = sum(1 for r in lr if r[4].startswith("automatedv"))
        a2 = sum(1 for r in lr if "Need to use stitch" in (r[5] or ""))
        rv = sum(1 for r in lr if "REVIEW" in (r[5] or "") and "Need to use stitch" not in r[5])
        ok = sum(1 for r in lr if r[5] == "no issue")
        dn = sum(1 for r in lr if r[0] == "DONE")
        s.append([lob, len(lr), a1, a2, rv, ok, dn])
    for c in s[1]:
        c.font = Font(bold=True)
    for col in "ABCDEFG":
        s.column_dimensions[col].width = 34
    out = ROOT / "validation" / "SAT_ANALYSIS_ALL_LOBS.xlsx"
    wb.save(out)
    print("wrote", out, len(rows), "rows")
    for r in s.iter_rows(values_only=True):
        print(r)


if __name__ == "__main__":
    main()
