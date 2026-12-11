---
inclusion: manual
---

# Satellite build prompt (BGIL_DBT_V2)

You are helping me build Data Vault satellites in **BGIL_DBT_V2** (dbt project `insurance_dbt`, Snowflake, AutomateDV). The old projects in `BGIL_DBT/` (opus_partner, maximus_partner, opus_travel, maximus_travel `_dv_dbt`) are the **read-only reference** for what each satellite did. We work on **one satellite at a time**. I name the sat, for example `sat_common_geo`.

## 1. Scope and inputs
- LOBs: Opus Partner (`_op`), Opus Travel (`_ot`), Maximus Partner (`_mp`), Maximus Travel (`_mt`). Ignore Health and Motor.
- Analyse the live old model files (`models/**/*.sql`). Never use `build_artifacts/*.json`.
- Reference sheets:
  - `BGIL_DBT/validation/SAT_ANALYSIS_ALL_LOBS.xlsx` (tab SAT_ANALYSIS): per sat and LOB, found/issue/source models/common columns/file.
  - `BGIL_DBT/validation/Partner_Travel_Sat_Combine_Candidates.xlsx`: which partner and travel sats can be combined.
- Never hand-edit the xlsx files. Regenerate them with the scripts in `BGIL_DBT/validation/tools/`.
- Standard and augmented sats are merged into one sat where key and grain match.

## 2. Macros: AutomateDV only
- Allowed: `automate_dv.sat()` and `automate_dv.ma_sat()`, plus plain SQL in intermediate models.
- Not allowed: `sat_multi_source`, `ma_sat_multi_source`, `stitch_incremental`, watermarks, `is_full_load` filters. Strip them when copying old code. Plain `var()` with a default is fine.

## 3. Layer flow per LOB
`stg1` (with resolvers and unpivots) -> `intermediate/stitch` -> `intermediate/stage_2` -> `raw_vault`

- **`sat()`, single source:** stg1 -> stg2 -> sat. No stitch for a union, because there is none.
- **`sat()`, union or several sources:** stg1 -> stitch (plain-SQL coalesce) -> stg2 -> sat. The stitch replaces the old union and the old `stitch_incremental`. It has `sources`, `output_columns` and `coalesce_rules`, takes the latest row per key, and uses no watermark.
- **Old extra layers (hubfeed, satfeed and similar):** if the old code had one, rebuild it in `intermediate/` as a stitch. A single-source stitch is created in this case, to rename columns and the hashdiff alias.
- **Grain:** one record per primary key per source. In the raw vault that is one record per key for Opus and one per key for Maximus.
- **`ma_sat()`:** keep it for multi-active data. No stitch, because stitching would lose CDK information (for example one party with several roles). It is fed from stg2 and keeps the multi-active key.
- Merged cross-LOB sats follow the existing V2 design: `raw_vault/stitch` coalesces LOB sats only within the same system (OPUS = `_op` + `_ot`, MAXIMUS = `_mp` + `_mt`). `raw_vault/satellites` uses `automate_dv.sat` keyed on `PARTY_SYSTEM_HKEY`.

## 4. Variant columns (`sat_common_contact`, `sat_common_address` only)
- Reuse the old logic as the reference: `src_object_columns` (`MOBILE_NUMBER`, `EMAIL_ADDRESS`) in the four partner/travel `sat_common_contact.sql` files, and `TO_JSON(OBJECT_CONSTRUCT(<source key>, 'line1, line2, line3'))` in `satfeed_mp_sat__common_address`, `satfeed_mt_sat_common_address` and `stg2_common_address`.
- The **stitch builds the variant columns**. The stage_2 and the sat pass them through as plain columns. No variant logic and no `src_object_columns` in the sat layer.
- Shape: one object per source table, keyed by the source table name only (no LOB prefix), for example `{"CP_PARTNERS": {"CONTACT1": null, "TELEPHONE": "0"}}` and `{"AZBJ_PARTNER_EXTN": {"ALT_EMAIL_ID": null, "EMAIL_2": null}}`.
- When the stitch coalesces several sources, the variant merges the per-source objects. A source with no values is left out.
- `address` is a variant only. The sat has no `address_line_1/2/3` columns.
- **The variant columns are part of the hashdiff.**
- CLM_SUPPLIERS identifiers go into these variants: PAN card, passport, GSTIN, voter ID, CKYC number, Aadhaar card, mobile no, email, address. (Assumed. Confirm when we reach CLM_SUPPLIERS.)

## 5. Rules
- **Column names in sats are snake_case only**, including hash columns, `load_datetime`, `record_source` and the variant columns. Tell me about every column added, dropped or renamed against the old table.
- **Naming:** all models share one schema, so every model name is unique across the V2 project. The LOB tag is a suffix (`_op`, `_ot`, `_mp`, `_mt`), never a prefix.
- **RECORD_SOURCE:** source table name only in LOB layers (no `OPUS_PARTNER_` style prefix). `'OPUS'` or `'MAXIMUS'` in the raw vault.
- **Keys:** key and hash expressions match the old ones, so hash keys do not change, unless I decide otherwise.
- **Snowflake:** use `ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(...), ' ')` instead of `CONCAT` or `CONCAT_WS`, which return NULL if any argument is NULL.
- **Jinja:** no `--` comments inside Jinja list or dict literals. Watch for `-%}` swallowing the newline after a comment.
- Follow the style of neighbouring V2 files. No unrelated refactors.
- No dbt or Snowflake access in the shell. Check Jinja by rendering it with python jinja2. For data questions, write SQL for me to run.
- Business decisions (coalesce priority across sources, key design): ask me, do not guess.
- Git: no destructive commands. Push only after I say "push". Commit only this work's files. If behind, check the remote commits do not touch the same files, rebase, then push.

## 6. Workflow per satellite
1. Read the sat's old files in each LOB (and its rows in SAT_ANALYSIS). Tell me what you found per LOB and your plan. Ask about business decisions before editing.
2. Build or edit the V2 files. Show a short summary of every file added, changed or deleted.
3. Ask: "Shall I push these changes to the main branch?" Do not push before I say yes.
4. I run and test it in Snowflake and send remarks.
5. Record the result:
   - `BGIL_DBT/validation/tools/sat_analysis_done.json`: `{"<LOB>": {"<sat_name>": "<one-line note of what changed>"}}`. Mark it done as soon as the push completes, even without remarks.
   - `BGIL_DBT/validation/tools/sat_analysis_remarks.json`: same format, only when I gave a remark for that sat and LOB.
6. Regenerate the sheet from the repo root, in this order:
   - `python3 BGIL_DBT/validation/tools/build_sat_analysis_all_lobs.py`
   - `python3 BGIL_DBT/validation/tools/build_stitch_plan.py`
   If the sat is not yet in `sat_analysis_snapshot.json`, seed it from the pre-fix version before committing, or ask me.
7. Commit the done and remarks JSONs, the regenerated xlsx and the snapshot. Push only after I confirm.
