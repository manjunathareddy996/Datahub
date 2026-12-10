"""Build BGIL_DBT/validation/BGIL_DBT_V2_Model_Review_Tracker.xlsx  (sheets: Dashboard, Models).

Lists every TRANSACTIONAL model of BGIL_DBT_V2 (hubs, links, sats, augmented sats). Sats and augmented sats get a reviewer
(Manju, Ashraf, Naina, Nitin, equal share, balanced by number of source feeds); hubs and links need no review.
Re-running refreshes the model list from the live model files and KEEPS the Reviewer / Review status / Review date /
Comments already entered for models that still exist.

Run with an interpreter that has xlsxwriter + openpyxl:   python3 build_v2_review_tracker.py
"""
import collections
import glob
import json
import os
import re

import openpyxl
import xlsxwriter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
M = f'{ROOT}/BGIL_DBT_V2/models'
VAL = f'{ROOT}/BGIL_DBT/validation'
OUT = f'{VAL}/BGIL_DBT_V2_Model_Review_Tracker.xlsx'
PEOPLE = ['Manju', 'Ashraf', 'Naina', 'Nitin']
LOBNAME = {'op': 'Opus Partner', 'ot': 'Opus Travel', 'mp': 'Maximus Partner', 'mt': 'Maximus Travel'}
SFX = {'opus_prtnr': 'op', 'opus_trv': 'ot', 'maxi_prtnr': 'mp', 'maxi_trv': 'mt'}
STATUSES = ['TO DO - Not started', 'TO DO - In review', 'TO DO - Changes needed', 'DONE - Approved', 'NOT REQUIRED']
FIRST, LAST = 5, 700          # Models sheet data rows used by the dashboard formulas (room to grow)
TYPES = ['HUB', 'LINK', 'SAT', 'AUG SAT']


def read(p):
    with open(p) as f:
        return f.read()


def lobs_of(text):
    codes = set(re.findall(r'stg2_(op|ot|mp|mt)_', text))
    codes |= {SFX[s] for s in re.findall(r'_(opus_prtnr|opus_trv|maxi_prtnr|maxi_trv)\b', text)}
    return [c for c in ('op', 'ot', 'mp', 'mt') if c in codes]


def system_of(codes):
    s = []
    if 'op' in codes or 'ot' in codes:
        s.append('OPUS')
    if 'mp' in codes or 'mt' in codes:
        s.append('MAXIMUS')
    return ' + '.join(s)


def stg2_count(nm):
    pat = re.compile(rf'^stg2_(op|ot|mp|mt)__{re.escape(nm)}(__.*)?$')
    return sum(1 for p in glob.glob(f'{M}/intermediate/**/stg2_*.sql', recursive=True) if pat.match(os.path.basename(p)[:-4]))


def load_pairs():
    """standard sat -> set of augmented sats merged into it (rating High / Medium / Low)."""
    out = collections.defaultdict(set)
    p = f'{VAL}/Partner_Travel_Sat_Combine_Candidates.xlsx'
    if not os.path.exists(p):
        return out
    rows = list(openpyxl.load_workbook(p, read_only=True)['Combine_Candidates'].iter_rows(values_only=True))
    hdr = rows[0]
    for r in rows[1:]:
        d = dict(zip(hdr, r))
        if d['Rating'] in ('High', 'Medium', 'Low'):
            out[d['Standard sat']].add(d['Augmented sat'])
    return out


def load_remarks():
    p = f'{VAL}/tools/sat_analysis_remarks.json'
    d = json.load(open(p)) if os.path.exists(p) else {}
    flag = set()
    for lob, sats in d.items():
        if isinstance(sats, dict):
            for sat, txt in sats.items():
                if 'V2' in str(txt):
                    flag.add(sat)
    return flag


def collect():
    pairs, remarks = load_pairs(), load_remarks()
    rows = []
    for typ, folder in (('HUB', 'hubs'), ('LINK', 'links'), ('SAT', 'satellites'), ('AUG SAT', 'satellites/augmented')):
        for p in sorted(glob.glob(f'{M}/raw_vault/{folder}/*.sql')):
            name = os.path.basename(p)[:-4]
            text = read(p)
            rel = os.path.relpath(p, ROOT)
            if typ in ('HUB', 'LINK'):
                lobs = lobs_of(text)
                entity, kind, weight = name.split('_', 1)[1], ('Hub' if typ == 'HUB' else 'Link'), 0
                aug, rem = '', ''
            else:
                m = re.search(r"source_model:\s*'([^']+)'", text)
                src = m.group(1) if m else ''
                sp = f'{M}/raw_vault/stitch/{src}.sql'
                stext = read(sp) if os.path.exists(sp) else ''
                lobs = lobs_of(stext)
                if 'ma_sat(' in text:
                    kind = 'Multi-active'
                elif 'object_agg' in stext:
                    kind = 'Standard + VARIANT'
                else:
                    kind = 'Standard'
                nm = name[4:]
                entity = name[8:] if typ == 'AUG SAT' else name[4:]
                weight = max(1, stg2_count(nm))
                aug = ', '.join(sorted(pairs.get(name, [])))
                rem = 'Yes' if name in remarks else ''
            rows.append(dict(type=typ, model=name, entity=entity, systems=system_of(lobs),
                             lobs=', '.join(LOBNAME[c] for c in lobs), kind=kind, aug=aug, remark=rem,
                             weight=weight, path=rel))
    return rows


def previous():
    """Reviewer / status / date / comments already entered (by model name)."""
    out = {}
    if not os.path.exists(OUT):
        return out
    ws = openpyxl.load_workbook(OUT)['Models']
    for r in range(FIRST, ws.max_row + 1):
        name = ws.cell(r, 3).value
        if name:
            out[name] = dict(reviewer=ws.cell(r, 10).value, status=ws.cell(r, 11).value, date=ws.cell(r, 12).value, comments=ws.cell(r, 13).value)
    return out


def assign(rows, prev):
    sats = [r for r in rows if r['type'] == 'SAT']
    augs = [r for r in rows if r['type'] == 'AUG SAT']
    total = len(sats) + len(augs)
    tgt = {p: total // 4 + (1 if i < total % 4 else 0) for i, p in enumerate(PEOPLE)}
    sq = {p: len(sats) // 4 + (1 if i < len(sats) % 4 else 0) for i, p in enumerate(PEOPLE)}
    quota = {'SAT': sq, 'AUG SAT': {p: tgt[p] - sq[p] for p in PEOPLE}}
    load = {p: 0 for p in PEOPLE}
    left = {t: dict(q) for t, q in quota.items()}
    for r in rows:
        r['reviewer'], r['status'], r['date'], r['comments'] = '-', 'NOT REQUIRED', None, None
    keep = []
    for typ, items in (('SAT', sats), ('AUG SAT', augs)):
        todo = []
        for r in items:
            old = prev.get(r['model'])
            if old and old['reviewer'] in PEOPLE:
                r.update(reviewer=old['reviewer'], status=old['status'] or STATUSES[0], date=old['date'], comments=old['comments'])
                left[typ][old['reviewer']] -= 1
                load[old['reviewer']] += r['weight']
            else:
                todo.append(r)
        for r in sorted(todo, key=lambda x: (-x['weight'], x['model'])):
            cand = [p for p in PEOPLE if left[typ][p] > 0] or PEOPLE
            who = min(cand, key=lambda p: (load[p], PEOPLE.index(p)))
            r.update(reviewer=who, status=STATUSES[0])
            left[typ][who] -= 1
            load[who] += r['weight']
    return load


def build(rows):
    wb = xlsxwriter.Workbook(OUT)
    dash = wb.add_worksheet('Dashboard')
    mod = wb.add_worksheet('Models')
    F = lambda **k: wb.add_format({'font_name': 'Calibri', 'font_size': 10, 'valign': 'vcenter', **k})
    title, note = F(bold=True, font_size=15, font_color='#1F3864'), F(italic=True, font_color='#595959')
    head = F(bold=True, font_color='#FFFFFF', bg_color='#1F3864', border=1, text_wrap=True, align='center')
    block = F(bold=True, font_size=11, font_color='#1F3864')
    lab, num = F(border=1), F(border=1, align='center')
    pct = F(border=1, align='center', num_format='0%')
    tot_l, tot_n, tot_p = F(border=1, bold=True, bg_color='#D9E1F2'), F(border=1, bold=True, bg_color='#D9E1F2', align='center'), F(border=1, bold=True, bg_color='#D9E1F2', align='center', num_format='0%')
    cell, cellc, wrap = F(border=1), F(border=1, align='center'), F(border=1, text_wrap=True)
    datef = F(border=1, align='center', num_format='dd-mmm-yyyy')

    # ---------------- Models sheet ----------------
    mod.write('A1', 'BGIL_DBT_V2 - transaction models (schema TRANSACTIONAL)', title)
    mod.write('A2', 'Hubs and links are listed but need no review. Fill Reviewer-owned columns: Review status, Review date, Comments. The Dashboard recalculates from this sheet.', note)
    hdr = ['#', 'Type', 'Model', 'Entity', 'Systems', 'LOBs', 'Kind', 'Augmented sat merged into this sat', 'Open V2 remark', 'Reviewer', 'Review status', 'Review date', 'Comments', 'File']
    for c, h in enumerate(hdr):
        mod.write(3, c, h, head)
    mod.set_row(3, 30)
    for i, r in enumerate(rows):
        x = FIRST - 1 + i
        vals = [i + 1, r['type'], r['model'], r['entity'], r['systems'], r['lobs'], r['kind'], r['aug'], r['remark'], r['reviewer'], r['status']]
        for c, v in enumerate(vals):
            mod.write(x, c, v, wrap if c in (5, 7) else (cellc if c in (0, 1, 8, 9, 10) else cell))
        if r['date']:
            mod.write(x, 11, r['date'], datef)
        else:
            mod.write_blank(x, 11, None, datef)
        mod.write(x, 12, r['comments'] or '', wrap)
        mod.write(x, 13, r['path'], cell)
    for col, w in zip('ABCDEFGHIJKLMN', (5, 9, 40, 30, 18, 40, 18, 34, 10, 11, 23, 13, 36, 70)):
        mod.set_column(f'{col}:{col}', w)
    mod.freeze_panes(FIRST - 1, 3)
    mod.autofilter(3, 0, FIRST - 2 + len(rows), 13)
    rng = f'{FIRST}:{LAST}'
    mod.data_validation(f'J{FIRST}:J{LAST}', {'validate': 'list', 'source': PEOPLE + ['-'], 'ignore_blank': True})
    mod.data_validation(f'K{FIRST}:K{LAST}', {'validate': 'list', 'source': STATUSES, 'ignore_blank': True})
    for crit, colr in (('TO DO - Changes needed', '#F8CBAD'), ('TO DO - In review', '#FFE699'), ('DONE', '#C6E0B4')):
        mod.conditional_format(f'K{FIRST}:K{LAST}', {'type': 'text', 'criteria': 'begins with', 'value': crit, 'format': wb.add_format({'bg_color': colr})})
    mod.conditional_format(f'A{FIRST}:N{LAST}', {'type': 'formula', 'criteria': f'=$K{FIRST}="NOT REQUIRED"', 'format': wb.add_format({'font_color': '#7F7F7F'})})

    # ---------------- Dashboard ----------------
    R = lambda col: f'Models!${col}${FIRST}:${col}${LAST}'
    status_of = lambda r: r['status']
    n = lambda f: sum(1 for r in rows if f(r))
    dash.write('A1', 'BGIL_DBT_V2 - Model Review Tracker', title)
    dash.write('A2', 'Sats and augmented sats are shared equally between 4 reviewers. Hubs and links need no review. Update Review status on the Models sheet; the numbers here are formulas.', note)

    dash.write('A4', 'OVERVIEW', block)
    ov = [
        ('Transaction models (all)', f'=COUNTA({R("C")})', len(rows)),
        ('Hubs', f'=COUNTIF({R("B")},"HUB")', n(lambda r: r['type'] == 'HUB')),
        ('Links', f'=COUNTIF({R("B")},"LINK")', n(lambda r: r['type'] == 'LINK')),
        ('Sats', f'=COUNTIF({R("B")},"SAT")', n(lambda r: r['type'] == 'SAT')),
        ('Augmented sats', f'=COUNTIF({R("B")},"AUG SAT")', n(lambda r: r['type'] == 'AUG SAT')),
        ('To review (sats + augmented sats)', '=B8+B9', n(lambda r: r['type'] in ('SAT', 'AUG SAT'))),
        ('DONE', f'=COUNTIF({R("K")},"DONE*")', n(lambda r: r['status'].startswith('DONE'))),
        ('TO DO - In review', f'=COUNTIF({R("K")},"TO DO - In review")', n(lambda r: r['status'] == 'TO DO - In review')),
        ('TO DO - Changes needed', f'=COUNTIF({R("K")},"TO DO - Changes needed")', n(lambda r: r['status'] == 'TO DO - Changes needed')),
        ('TO DO - Not started', f'=COUNTIF({R("K")},"TO DO - Not started")', n(lambda r: r['status'] == 'TO DO - Not started')),
        ('% complete', '=IFERROR(B11/B10,0)', (n(lambda r: r['status'].startswith('DONE')) / max(1, n(lambda r: r['type'] in ('SAT', 'AUG SAT'))))),
        ('TO DO with an open V2 remark', f'=COUNTIFS({R("I")},"Yes",{R("K")},"TO DO*")', n(lambda r: r['remark'] == 'Yes' and r['status'].startswith('TO DO'))),
    ]
    for i, (l, f, v) in enumerate(ov):
        dash.write(4 + i, 0, l, lab)
        dash.write_formula(4 + i, 1, f, pct if l == '% complete' else num, v)

    # by reviewer
    dash.write('D4', 'BY REVIEWER', block)
    rh = ['Reviewer', 'Assigned', 'Sats', 'Aug sats', 'Done', 'In review', 'Changes needed', 'Not started', '% complete']
    for c, h in enumerate(rh):
        dash.write(4, 3 + c, h, head)
    dash.set_row(4, 30)
    for i, p in enumerate(PEOPLE):
        rr = 5 + i
        xr = rr + 1
        mine = [r for r in rows if r['reviewer'] == p]
        a, s_, g = len(mine), sum(1 for r in mine if r['type'] == 'SAT'), sum(1 for r in mine if r['type'] == 'AUG SAT')
        dn = sum(1 for r in mine if r['status'].startswith('DONE'))
        ir = sum(1 for r in mine if r['status'] == 'TO DO - In review')
        cn = sum(1 for r in mine if r['status'] == 'TO DO - Changes needed')
        ns = sum(1 for r in mine if r['status'] == 'TO DO - Not started')
        dash.write(rr, 3, p, lab)
        dash.write_formula(rr, 4, f'=COUNTIF({R("J")},D{xr})', num, a)
        dash.write_formula(rr, 5, f'=COUNTIFS({R("J")},D{xr},{R("B")},"SAT")', num, s_)
        dash.write_formula(rr, 6, f'=COUNTIFS({R("J")},D{xr},{R("B")},"AUG SAT")', num, g)
        dash.write_formula(rr, 7, f'=COUNTIFS({R("J")},D{xr},{R("K")},"DONE*")', num, dn)
        dash.write_formula(rr, 8, f'=COUNTIFS({R("J")},D{xr},{R("K")},"TO DO - In review")', num, ir)
        dash.write_formula(rr, 9, f'=COUNTIFS({R("J")},D{xr},{R("K")},"TO DO - Changes needed")', num, cn)
        dash.write_formula(rr, 10, f'=COUNTIFS({R("J")},D{xr},{R("K")},"TO DO - Not started")', num, ns)
        dash.write_formula(rr, 11, f'=IFERROR(H{xr}/E{xr},0)', pct, (dn / a) if a else 0)
    tr = 5 + len(PEOPLE)
    dash.write(tr, 3, 'Total', tot_l)
    allr = [r for r in rows if r['reviewer'] in PEOPLE]
    cv = [len(allr), sum(1 for r in allr if r['type'] == 'SAT'), sum(1 for r in allr if r['type'] == 'AUG SAT'),
          sum(1 for r in allr if r['status'].startswith('DONE')), sum(1 for r in allr if r['status'] == 'TO DO - In review'),
          sum(1 for r in allr if r['status'] == 'TO DO - Changes needed'), sum(1 for r in allr if r['status'] == 'TO DO - Not started')]
    for c, col in enumerate('EFGHIJK'):
        dash.write_formula(tr, 4 + c, f'=SUM({col}6:{col}{5 + len(PEOPLE)})', tot_n, cv[c])
    dash.write_formula(tr, 11, f'=IFERROR(H{tr + 1}/E{tr + 1},0)', tot_p, (cv[3] / cv[0]) if cv[0] else 0)
    dash.conditional_format(f'L6:L{5 + len(PEOPLE)}', {'type': 'data_bar', 'bar_color': '#70AD47', 'min_type': 'num', 'min_value': 0, 'max_type': 'num', 'max_value': 1})

    # by type
    base = tr + 3
    dash.write(base - 1, 3, 'BY MODEL TYPE', block)
    th = ['Type', 'Total', 'Done', 'In review', 'Changes needed', 'Not started', '% complete']
    for c, h in enumerate(th):
        dash.write(base, 3 + c, h, head)
    dash.set_row(base, 30)
    for i, t in enumerate(('SAT', 'AUG SAT')):
        rr = base + 1 + i
        xr = rr + 1
        its = [r for r in rows if r['type'] == t]
        dn = sum(1 for r in its if r['status'].startswith('DONE'))
        dash.write(rr, 3, t, lab)
        dash.write_formula(rr, 4, f'=COUNTIF({R("B")},D{xr})', num, len(its))
        dash.write_formula(rr, 5, f'=COUNTIFS({R("B")},D{xr},{R("K")},"DONE*")', num, dn)
        dash.write_formula(rr, 6, f'=COUNTIFS({R("B")},D{xr},{R("K")},"TO DO - In review")', num, sum(1 for r in its if r['status'] == 'TO DO - In review'))
        dash.write_formula(rr, 7, f'=COUNTIFS({R("B")},D{xr},{R("K")},"TO DO - Changes needed")', num, sum(1 for r in its if r['status'] == 'TO DO - Changes needed'))
        dash.write_formula(rr, 8, f'=COUNTIFS({R("B")},D{xr},{R("K")},"TO DO - Not started")', num, sum(1 for r in its if r['status'] == 'TO DO - Not started'))
        dash.write_formula(rr, 9, f'=IFERROR(F{xr}/E{xr},0)', pct, (dn / len(its)) if its else 0)
    tt = base + 3
    dash.write(tt, 3, 'Total', tot_l)
    ts = [r for r in rows if r['type'] in ('SAT', 'AUG SAT')]
    tv = [len(ts), sum(1 for r in ts if r['status'].startswith('DONE')), sum(1 for r in ts if r['status'] == 'TO DO - In review'),
          sum(1 for r in ts if r['status'] == 'TO DO - Changes needed'), sum(1 for r in ts if r['status'] == 'TO DO - Not started')]
    for c, col in enumerate('EFGHI'):
        dash.write_formula(tt, 4 + c, f'=SUM({col}{base + 2}:{col}{base + 3})', tot_n, tv[c])
    dash.write_formula(tt, 9, f'=IFERROR(F{tt + 1}/E{tt + 1},0)', tot_p, (tv[1] / tv[0]) if tv[0] else 0)

    # chart: work per reviewer
    ch = wb.add_chart({'type': 'bar', 'subtype': 'stacked'})
    for col, name, colr in (('H', 'Done', '#70AD47'), ('I', 'In review', '#FFC000'), ('J', 'Changes needed', '#ED7D31'), ('K', 'Not started', '#BFBFBF')):
        ch.add_series({'name': name, 'categories': f'=Dashboard!$D$6:$D${5 + len(PEOPLE)}', 'values': f'=Dashboard!${col}$6:${col}${5 + len(PEOPLE)}', 'fill': {'color': colr}})
    ch.set_title({'name': 'Review progress by reviewer', 'name_font': {'size': 11}})
    ch.set_legend({'position': 'bottom'})
    ch.set_size({'width': 560, 'height': 260})
    dash.insert_chart(f'D{tt + 3}', ch)

    dash.set_column('A:A', 36)
    dash.set_column('B:B', 10)
    dash.set_column('C:C', 3)
    dash.set_column('D:D', 12)
    dash.set_column('E:L', 12)
    dash.activate()
    dash.set_first_sheet()
    wb.close()


def main():
    rows = collect()
    prev = previous()
    load = assign(rows, prev)
    build(rows)
    c = collections.Counter(r['type'] for r in rows)
    per = collections.Counter((r['reviewer'], r['type']) for r in rows if r['reviewer'] in PEOPLE)
    print('models:', dict(c), '| total', len(rows))
    for p in PEOPLE:
        print(f"  {p:7s} sats {per[(p, 'SAT')]:3d}  aug {per[(p, 'AUG SAT')]:3d}  total {per[(p, 'SAT')] + per[(p, 'AUG SAT')]:3d}  feeds-weight {load[p]}")
    print('written', OUT)


if __name__ == '__main__':
    main()
