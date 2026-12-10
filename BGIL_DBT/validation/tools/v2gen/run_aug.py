"""Merge augmented sats into their standard sats (rating High/Medium/Low) and build the leftover augmented sats
under raw_vault/satellites/augmented/.   Usage: python3 run_aug.py [--write] [--only <sat>]"""
import collections
import os
import sys

import openpyxl

import gen
import genma
import genv

ROOT = '/home/shaikh-ashraf/Documents/LUMIQ_GIT/Datahub/BGIL_DBT/validation'
TAG = {('Partner', 'OPUS'): 'op', ('Travel', 'OPUS'): 'ot', ('Partner', 'MAXIMUS'): 'mp', ('Travel', 'MAXIMUS'): 'mt'}
NAME = {'op': 'OPUS PARTNER', 'ot': 'OPUS TRAVEL', 'mp': 'MAXIMUS PARTNER', 'mt': 'MAXIMUS TRAVEL'}
RANK_OK = ('High', 'Medium', 'Low')

wb = openpyxl.load_workbook(f'{ROOT}/Partner_Travel_Sat_Combine_Candidates.xlsx', read_only=True)
rows = list(wb['Combine_Candidates'].iter_rows(values_only=True))
hdr = rows[0]
pairs = [dict(zip(hdr, r)) for r in rows[1:]]
merge = {}
for r in pairs:
    lob = TAG[(r['Domain'], r['Build'])]
    if r['Rating'] in RANK_OK:
        merge[(r['Standard sat'], lob)] = r['Augmented sat']

ws = openpyxl.load_workbook(f'{ROOT}/SAT_ANALYSIS_ALL_LOBS.xlsx', read_only=True)['SAT_ANALYSIS']
yes = collections.defaultdict(set)
for r in list(ws.iter_rows(values_only=True))[1:]:
    if r[3] == 'YES' and r[2] in NAME.values():
        yes[r[1]].add([k for k, v in NAME.items() if v == r[2]][0])


def pick(sat, aug_by_lob, only_lobs):
    if sat in gen.VARIANT_CFG:
        return genv
    for lob in gen.LOBS:
        if only_lobs is not None and lob not in only_lobs:
            continue
        sp = gen.get_sp(lob, sat, (aug_by_lob or {}).get(lob))
        if sp and sp['sources'] and sp['ma']:
            return genma
    return gen


def write(files, prefix_fix=False):
    for rel, txt in files.items():
        if prefix_fix and rel.startswith('raw_vault/satellites/'):
            rel = rel.replace('raw_vault/satellites/', 'raw_vault/satellites/augmented/', 1)
        p = f'{gen.V2}/{gen.newrel(rel)}'
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w').write(txt)


def main():
    do_write = '--write' in sys.argv
    only = sys.argv[sys.argv.index('--only') + 1] if '--only' in sys.argv else None
    # 1. standard sats that receive an augmented partner
    std_map = collections.defaultdict(dict)
    for (std, lob), aug in merge.items():
        std_map[std][lob] = aug
    merged_lobs = collections.defaultdict(set)
    for (std, lob), aug in merge.items():
        merged_lobs[aug].add(lob)
    n1 = n2 = 0
    for std in sorted(std_map):
        if only and only not in (std,):
            continue
        gen.WARN.clear()
        mod = pick(std, std_map[std], None)
        sps, files = mod.build(std, aug_by_lob=std_map[std])
        print(f'MERGE {std} <- {std_map[std]} via {mod.__name__}: {len(files)} files', ('| WARN ' + '; '.join(gen.WARN[:3])[:300]) if gen.WARN else '')
        if do_write:
            write(files)
        n1 += 1
    # 2. leftover augmented sats
    for aug in sorted(a for a in yes if a.startswith('sat_aug_')):
        if only and only != aug:
            continue
        left = yes[aug] - merged_lobs.get(aug, set())
        if not left:
            continue
        gen.WARN.clear()
        mod = pick(aug, None, left)
        try:
            sps, files = mod.build(aug, only_lobs=left)
        except SystemExit as e:
            print(f'SKIP {aug}: {e}')
            continue
        print(f'AUG   {aug} lobs={sorted(left)} via {mod.__name__}: {len(files)} files', ('| WARN ' + '; '.join(gen.WARN[:3])[:300]) if gen.WARN else '')
        if do_write:
            write(files, prefix_fix=True)
        n2 += 1
    print('merged std sats:', n1, ' leftover aug sats:', n2)


main()
