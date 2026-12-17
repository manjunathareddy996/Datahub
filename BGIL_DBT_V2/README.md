# insurance_dbt (BGIL_DBT_V2)

Common Data Vault project (AutomateDV only) for Opus and Maximus, Partner and Travel, plus Opus Motor (hub feeds only so far).
Folders are named after the layers and their Snowflake schemas: `intermediate` (schema INTERMEDIATE) and `raw_vault` (schema TRANSACTIONAL).

## Layout

```
models/
  intermediate/                 everything owned by ONE source LOB, grouped by source system, then LOB
    opus/    partner/  (opus_prtnr)    travel/ (opus_trv)    motor/ (opus_mtr)
    maximus/ partner/  (maxi_prtnr)    travel/ (maxi_trv)
      staging/    stg1: one cast view per source table, resolvers, KYC stages, unpivots, source yml
      stage_2/    stg2: hash key, typed payload, LOAD_DATETIME, RECORD_SOURCE   (hub/ and link/ feeds in subfolders)
      stitch/     LOB stitch: one row per key from several sources (plain SQL, coalesce in source order)
      lob_sats/   sat_<name>_<lob>   (opus_prtnr | opus_trv | opus_mtr | maxi_prtnr | maxi_trv)
  raw_vault/                    merged layer over all systems
    hubs/  links/
    stitch/       merged stitch (views, schema INTERMEDIATE): LOB sats of one system -> one row per key per system;
                  union feed for multi-active sats
    satellites/   merged sats, key <KEY>_SYSTEM_HKEY, record source column SOURCE_SYSTEM ('OPUS' | 'MAXIMUS')
    satellites/augmented/   augmented sats that are not merged into a standard sat
  marts/          (empty)
```

Schemas and materialisations are set per folder in `dbt_project.yml`
(`intermediate/**` -> INTERMEDIATE, `raw_vault/hubs|links|satellites` -> TRANSACTIONAL, `raw_vault/stitch` -> INTERMEDIATE).
A model's table is its schema + name, so moving a file between folders never rebuilds it as long as that config is kept.

## Tags and running one source

| Tag | Selects |
|---|---|
| `opus`, `maximus` | all LOB layers of that system |
| `opus_prtnr`, `opus_trv`, `opus_mtr`, `maxi_prtnr`, `maxi_trv` | one LOB |
| `stg1`, `stg2`, `lob_stitch`, `lob_sat` | one layer of the LOB folders |
| `raw_vault` | merged layer; `hub`, `lnk`, `vault_stitch`, `sat` pick one object type |

```
dbt run -s tag:opus                          # Opus: staging -> stg2 -> LOB stitches -> LOB sats
dbt run -s intermediate.maximus.travel       # same by folder (one LOB)
dbt run -s tag:opus_prtnr,tag:lob_sat        # one layer of one LOB
dbt run -s raw_vault                         # hubs, links, merged stitches and sats
```

The merged layer lists the stg2 / LOB-sat models of every LOB, so `raw_vault` needs those models to exist.
Run the LOB layers of a source before the merged layer, or use `dbt run -s +raw_vault` to build everything it needs.

## Conventions

- Model names are unique across the project (all models of a layer share one schema). The LOB tag is a suffix:
  `sat_<name>_<lob>` for LOB sats, `stitch_<name>_<lob>` for LOB stitches, `stg2_<lob>__<name>` for stg2.
  LOB sat suffixes are `_opus_prtnr`, `_opus_trv`, `_opus_mtr`, `_maxi_prtnr`, `_maxi_trv`; stitch and stg2 use `op`, `ot`, `om`, `mp`, `mt`.
- `RECORD_SOURCE` is the source table name in LOB layers and `OPUS` / `MAXIMUS` in the merged layer.
- Hubs, links and sats carry `DBT_RUN_TS` (`dbt_run_ts()` macro, run start time in IST).
- Variant columns (`sat_common_contact`, `sat_common_address`, `sat_party_identification`) are built in the stitch and cast to VARIANT.
- Multi-active sats (`ma_sat`) are never stitched: stg2 per source -> `union_<sat>` -> merged `ma_sat`.

## Adding a LOB or a source

1. New LOB: create `models/intermediate/<system>/<lob>/{staging,stage_2,stitch,lob_sats}` and add a block for it under
   `intermediate:` in `dbt_project.yml` (copy an existing LOB block, change the folder name and the LOB tag).
2. Add the LOB's stg2 feeds to the `raw_vault` hubs and links, and its LOB sats to the merged stitches (`raw_vault/stitch`).
3. New source table in an existing LOB: new stg1 and stg2 files in that LOB's folders, then add the source to the LOB stitch
   (or the hub / link source list if it is a hub / link feed).
