"""Multi-active satellites (ma_sat): per-source stg2 -> raw_vault/stitch/union_<sat> -> merged ma_sat on <KEY>_SYSTEM_HKEY.
No stitch/coalesce (it would lose the multi-active key).  Usage: python3 genma.py <sat> [--write]"""
import json
import os
import re
import sys

import gen
from gen import LOBS, V2, short

PFX = re.compile(r'^(stg_op__|stg_ot__|stg_mp__|stg_mt__|stage_kyc__|resolved_mt__|up_mt__|unpivot_mp__|unpivot_mt__)')


def tail(model):
    t = PFX.sub('', model)
    t = re.sub(r'__sat_[a-z_]+$', '', t)
    return t


def build(sat, aug_by_lob=None, only_lobs=None):
    sps = {}
    for lob in LOBS:
        if only_lobs is not None and lob not in only_lobs:
            continue
        sp = gen.get_sp(lob, sat, (aug_by_lob or {}).get(lob))
        if sp and sp['sources']:
            sps[lob] = sp
    nm = short(sat)
    key = next(iter(sps.values()))['key']
    base = key.replace('_HKEY', '')
    nk = key.replace('_HKEY', '_NK')
    cdk = []
    payload = []
    for sp in sps.values():
        for c in sp['cdk']:
            if c not in cdk:
                cdk.append(c)
        for c in sp['payload']:
            if c not in payload:
                payload.append(c)
    if not cdk:
        raise SystemExit(f'{sat}: no cdk in any LOB')
    cols_all = cdk + [c for c in payload if c not in cdk]  # hashed + carried by every stg2
    files, parts = {}, []
    used = set()
    for lob, sp in sps.items():
        d = LOBS[lob]
        for lf in sp['sources']:
            n = f"stg2_{lob}__{nm}__{tail(lf['model'])}"[:90]
            i = 2
            while n in used:
                n = f"stg2_{lob}__{nm}__{tail(lf['model'])}"[:84] + f'_{i}'
                i += 1
            used.add(n)
            have = {c['tgt'].upper(): c for c in lf['cols']}
            for k in cdk:
                if k not in have:
                    gen.warn(f"[{lob}] {sat}: multi-active key {k} is null-padded for source {lf['model']}")
            der = ['  DBT_RUN_TS: "{{ dbt_run_ts() }}"',
                   f"  {nk}: " + json.dumps(f"'{lf['prefix'] or sp['prefix']}|' || ({lf['key_expr']})")]
            for c in cols_all:
                if c in have:
                    e = have[c]['expr'] + (f"::{have[c]['cast']}" if have[c].get('cast') else '')
                else:
                    e = 'cast(null as varchar)'
                der.append(f"  {c}: {json.dumps(e)}")
            der.append(f"  LOAD_DATETIME: {json.dumps(lf['ldts'])}")
            der.append(f"  RECORD_SOURCE: '!{lf['tag']}'")
            hcols = '\n'.join(f"      - '{c}'" for c in cols_all)
            files[f"intermediate/stage_2/{d['sysdir']}/{d['domain']}/{n}.sql"] = f"""{{{{ config(materialized='view') }}}}
-- stg2 for {sat.upper()} ({d['system'].title()} {d['domain'].title()}), source {lf['tag']}: multi-active, so no stitch.
-- Unioned with the other sources in union_{nm}; never coalesced. Multi-active key = {', '.join(cdk)}.
-- Columns the source does not carry are null-padded so every stg2 of the sat is union-compatible.
-- RECORD_SOURCE = source table name only; it is not in the HASHDIFF.
{{%- set yaml_metadata -%}}
source_model: '{lf['model']}'
hashed_columns:
  {key}: '{nk}'
  HASHDIFF:
    is_hashdiff: true
    columns:
{hcols}
derived_columns:
{chr(10).join(der)}
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}}}
"""
            parts.append((n, d['system']))
    sel = lambda n, s: (f"    select\n        {key},\n        '{s}' as SOURCE_SYSTEM,\n" + ''.join(f"        {c},\n" for c in cols_all) +
                        f"        HASHDIFF,\n        LOAD_DATETIME\n    from {{{{ ref('{n}') }}}}\n    where {key} is not null")
    union = '\n    union all\n'.join(sel(n, s) for n, s in parts)
    part_by = ', '.join([key, 'SOURCE_SYSTEM'] + cdk)
    srcs_by_sys = '\n'.join("--       %-8s= %s" % (s, ', '.join(n for n, sy in parts if sy == s)) for s in ('OPUS', 'MAXIMUS') if any(sy == s for _, sy in parts))
    files[f"raw_vault/stitch/union_{nm}.sql"] = f"""{{{{ config(materialized='view') }}}}
-- FEED for the merged {sat.upper()} (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the rows and lose the multi-active key
-- ({', '.join(cdk)}). Replaces the old satfeeds / per-source unions of the four LOBs.
{srcs_by_sys}
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); no RECORD_SOURCE column.
--     It is not in the HASHDIFF.
--   * {base}_SYSTEM_HKEY = hash({key}, SOURCE_SYSTEM) is the merged sat's key, so each system's active set is versioned on its own.
--     {key} is carried as a plain column for joins to the parent.
--   * Exact duplicates (same key, system and multi-active key) are collapsed to the latest row, so two sources giving
--     the same row do not count twice. Rows with a NULL key are dropped. Ties on LOAD_DATETIME are broken by HASHDIFF
--     so the same row wins on every run (without it Snowflake picked a random row and re-runs inserted "changes").
--   * LOAD_DATETIME is the ACTIVE-SET time: the latest LOAD_DATETIME of all rows of the key. ma_sat treats only the rows
--     at a key's latest LOAD_DATETIME as the current set; with mixed per-row times its count check never matched and
--     every run re-inserted the whole set. The row's own time is kept in SOURCE_LOAD_DATETIME (not in the HASHDIFF).
with unioned as (
{union}
),
latest_per_cdk as (
    select *, LOAD_DATETIME as SOURCE_LOAD_DATETIME
    from unioned
    qualify row_number() over (
        partition by {part_by}
        order by LOAD_DATETIME desc, HASHDIFF desc
    ) = 1
)
select
    {{{{ automate_dv.hash(columns=['{key}', 'SOURCE_SYSTEM'], alias='{base}_SYSTEM_HKEY') }}}},
    {key},
    SOURCE_SYSTEM,
{''.join(f"    {c},{chr(10)}" for c in cols_all)}    HASHDIFF,
    max(SOURCE_LOAD_DATETIME) over (partition by {key}, SOURCE_SYSTEM) as LOAD_DATETIME,
    SOURCE_LOAD_DATETIME,
    {{{{ dbt_run_ts() }}}} as DBT_RUN_TS
from latest_per_cdk
"""
    cdk_y = '\n'.join(f"  - '{c}'" for c in cdk)
    pay_y = '\n'.join(f"  - '{c}'" for c in payload)
    files[f"raw_vault/satellites/{sat}.sql"] = f"""{{{{ config(materialized='incremental') }}}}
-- Merged {sat.upper()}: multi-active satellite, as in the old builds. Multi-active key (src_cdk) = {', '.join(cdk)}.
-- Keyed on {base}_SYSTEM_HKEY = hash({key}, SOURCE_SYSTEM): each system has its own active set and history, so a
-- change in one system never re-inserts the other system's rows. SOURCE_SYSTEM is the record source column
-- (no RECORD_SOURCE column). {key} is kept as an extra column for joins to the parent.
-- Loads union_{nm} (Opus + Maximus). No stitch: stitching would lose the multi-active rows.
-- LOAD_DATETIME is the active-set time (same for every row of a key, see union_{nm});
-- SOURCE_LOAD_DATETIME is each row's own source time (extra column, not in the HASHDIFF).
{{%- set yaml_metadata -%}}
source_model: 'union_{nm}'
src_pk: '{base}_SYSTEM_HKEY'
src_extra_columns:
  - '{key}'
  - 'SOURCE_LOAD_DATETIME'
  - 'DBT_RUN_TS'
src_cdk:
{cdk_y}
src_payload:
{pay_y}
src_hashdiff: 'HASHDIFF'
src_ldts: 'LOAD_DATETIME'
src_source: 'SOURCE_SYSTEM'
{{%- endset -%}}
{{% set metadata_dict = fromyaml(yaml_metadata) %}}
{{{{ automate_dv.ma_sat(src_pk=metadata_dict['src_pk'],
                       src_cdk=metadata_dict['src_cdk'],
                       src_payload=metadata_dict['src_payload'],
                       src_extra_columns=metadata_dict['src_extra_columns'],
                       src_hashdiff=metadata_dict['src_hashdiff'],
                       src_ldts=metadata_dict['src_ldts'],
                       src_source=metadata_dict['src_source'],
                       source_model=metadata_dict['source_model']) }}}}
"""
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
