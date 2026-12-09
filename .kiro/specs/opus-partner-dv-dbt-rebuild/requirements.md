# Requirements Document

## Introduction

This feature rebuilds the `opus_partner_dv_dbt` dbt project from scratch under `BGIL_DBT/opus_partner_dv_dbt`. The previous version, kept in `BGIL_DBT/old_models/opus_partner_dv_dbt`, relied on custom macros (`sat_multi_source`, `ma_sat_multi_source`, `stitch_incremental`, `watermark`) and on a `DBT_RUN_TS` watermark that filtered every stitch view incrementally. The rebuild removes those custom macros. Every satellite is built with the stock AutomateDV `automate_dv.sat` macro only. A satellite that has several stg2 feeds reads one stitch view that combines those feeds and scans its full source on every run. Change detection comes only from the AutomateDV satellite logic (HASHDIFF comparison against the latest row per primary key).

Satellites are named `<sat_name>_op`, where `<sat_name>` is the existing shared satellite name (for example `sat_agreement_definition` becomes `sat_agreement_definition_op`). RECORD_SOURCE carries only the source-system label `OPUS` or `MAXIMUS`.

Sibling projects `maximus_partner_dv_dbt`, `maximus_travel_dv_dbt` and the other `opus_*` projects are the reference for folder layout, hash-key suffixes and stg2 conventions, as required by `.kiro/steering/modeller-learnings.md`. dbt is not installed locally, so verification is by inspection.

## Glossary

- **Rebuild_Project**: The new dbt project `BGIL_DBT/opus_partner_dv_dbt`.
- **Old_Project**: The previous dbt project in `BGIL_DBT/old_models/opus_partner_dv_dbt`, used as a read-only reference.
- **Sat_Model**: A dbt model in the Rebuild_Project that materializes an incremental satellite using `automate_dv.sat`.
- **OP_Suffix**: The `_op` suffix appended to a satellite name, giving `<sat_name>_op`.
- **Stock_Sat_Macro**: The `automate_dv.sat` macro supplied by the AutomateDV package, unmodified.
- **Custom_Macro**: Any macro defined under the Rebuild_Project `macros` folder that implements Data Vault loading logic. Examples are `sat_multi_source`, `ma_sat_multi_source` and `stitch_incremental`.
- **Stg2_Feed**: A stg2 view model that supplies a primary key, HASHDIFF, LOAD_DATETIME, RECORD_SOURCE and payload columns to one satellite.
- **Stitch_View**: A view model that combines two or more Stg2_Feeds for one satellite into one row set at the satellite's primary-key grain.
- **Full_Scan**: Reading all rows of the source models with no LOAD_DATETIME, DBT_RUN_TS or watermark filter.
- **Record_Source_Label**: The RECORD_SOURCE value, either `OPUS` or `MAXIMUS`.
- **Source_LOB_Table_String**: The long RECORD_SOURCE form used in the Old_Project, such as `OPUS_PARTNER_BJAZ_CTNGY_FF_DTLS_EXTN`.
- **Plumbing_Macro**: A non-loading helper macro such as `generate_schema_name`, used only for schema naming or environment handling.
- **Reviewer**: The person who inspects the Rebuild_Project against these requirements.

## Requirements

### Requirement 1: Project scaffold

**User Story:** As a data engineer, I want a fresh `opus_partner_dv_dbt` project, so that the rebuild carries no leftover custom logic from the old project.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL reside at `BGIL_DBT/opus_partner_dv_dbt` and contain a `dbt_project.yml` file, a `packages.yml` file and a `models` folder at the project root.
2. THE Rebuild_Project SHALL declare the `automate_dv` package in `packages.yml` with the same package name and version as the sibling LOB projects, so that `dbt deps` completes with exit code 0.
3. THE Rebuild_Project SHALL define the source database variable, source schema variable, profile name and folder layout with values identical to those in the Old_Project, except where the sibling LOB projects use a different folder layout. In that case, THE Rebuild_Project SHALL use the sibling LOB layout.
4. WHEN the rebuild completes, THE Rebuild_Project SHALL leave every file in the Old_Project folder with the same content and modification timestamp as before the rebuild started.
5. WHERE a Plumbing_Macro is required, THE Rebuild_Project SHALL include only that Plumbing_Macro in its `macros` folder, and the `macros` folder SHALL contain 0 other macro files.
6. WHEN `dbt parse` is run in the Rebuild_Project, THE Rebuild_Project SHALL complete with exit code 0 and report 0 configuration errors.
7. IF any Old_Project custom model, macro or test file is found copied into the Rebuild_Project, THEN THE Rebuild_Project SHALL be treated as failing this requirement, and the verification step SHALL list each offending file path.

### Requirement 2: Custom macro removal

**User Story:** As a data engineer, I want no custom loading macros, so that every load uses documented AutomateDV behavior.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL contain zero Custom_Macro definitions, so that a search of every macro file in the Rebuild_Project finds no macro other than those supplied by the installed AutomateDV and dbt_utils packages.
2. THE Rebuild_Project SHALL contain zero models that call `sat_multi_source`, `ma_sat_multi_source`, `stitch_incremental` or any other Custom_Macro, so that a search of every model file for those macro names returns zero matches.
3. THE Rebuild_Project SHALL load every satellite with the Stock_Sat_Macro, so that each satellite model contains exactly one call to the Stock_Sat_Macro and zero calls to any other loading macro.
4. IF a satellite shape cannot be expressed with the Stock_Sat_Macro, THEN THE Rebuild_Project SHALL list that satellite in an open-items section of the project README, with the satellite name and the reason the Stock_Sat_Macro cannot express it, and SHALL NOT add a Custom_Macro or a model for that satellite.
5. IF a model calls a Custom_Macro, THEN THE Rebuild_Project SHALL fail its validation check, report the model name and the macro name, and exit with a non-zero status.

### Requirement 3: Satellite naming with OP_Suffix

**User Story:** As a data engineer, I want OPUS satellites to carry the `_op` suffix, so that OPUS rows land in their own tables.

#### Acceptance Criteria

1. THE Sat_Model name SHALL equal the shared satellite name followed by the OP_Suffix, entirely in lowercase, with exactly one `_op` suffix appended and no other characters added, for example `sat_agreement_definition_op`.
2. THE Sat_Model SHALL materialize a table whose name equals the Sat_Model name, with identical spelling and lowercase characters.
3. WHEN a Sat_Model has Stg2_Feeds, THE Stg2_Feed model names SHALL contain the full Sat_Model name as a substring, so that each Stg2_Feed maps to exactly one satellite.
4. THE Rebuild_Project SHALL leave hub and link model names unchanged from the Old_Project unless the Reviewer states otherwise.
5. IF a Sat_Model name produced by criterion 1 exceeds 128 characters or matches the name of another model in the Rebuild_Project, THEN THE Rebuild_Project SHALL flag that Sat_Model as a naming conflict for Reviewer decision and SHALL NOT materialize a table for it until the Reviewer resolves the conflict.

### Requirement 4: Single-feed satellites

**User Story:** As a data engineer, I want a satellite with one stg2 feed to read that feed directly, so that the model stays minimal.

#### Acceptance Criteria

1. WHEN a satellite has exactly one Stg2_Feed, THE Sat_Model SHALL pass that Stg2_Feed as the only entry in `source_model` of the Stock_Sat_Macro, with no UNION, JOIN or intermediate model between the Stg2_Feed and the Stock_Sat_Macro.
2. THE Sat_Model SHALL pass exactly these five parameters to the Stock_Sat_Macro: `src_pk`, `src_payload`, `src_hashdiff`, `src_ldts` and `src_source`, each with a non-empty value.
3. IF any of `src_pk`, `src_payload`, `src_hashdiff`, `src_ldts` or `src_source` is missing or empty in the Sat_Model, THEN THE Sat_Model SHALL fail at dbt compile or run time with an error identifying the missing parameter, and no rows SHALL be written to the satellite table.
4. THE Sat_Model SHALL resolve to `materialized='incremental'` through the satellite configuration in `dbt_project.yml`, with no `materialized` override in the Sat_Model's own config block.
5. THE Sat_Model SHALL contain no filter on LOAD_DATETIME, DBT_RUN_TS or any other watermark column in its own SQL, including WHERE, HAVING and JOIN ON clauses.

### Requirement 5: Multi-feed satellites through a Stitch_View

**User Story:** As a data engineer, I want a satellite with several stg2 feeds to read one stitch view, so that the Stock_Sat_Macro still receives a single source.

#### Acceptance Criteria

1. WHEN a satellite has two or more Stg2_Feeds, THE Rebuild_Project SHALL provide exactly one Stitch_View for that satellite.
2. WHEN a satellite has two or more Stg2_Feeds, THE Sat_Model SHALL pass the Stitch_View, or the stg2 view built on it, as the only `source_model` of the Stock_Sat_Macro, and no other model SHALL appear in the `source_model` argument.
3. WHEN the Stitch_View is built, THE Stitch_View SHALL perform a Full_Scan of every Stg2_Feed or staging model it combines, with no filter on LOAD_DATETIME and no incremental predicate.
4. THE Stitch_View SHALL be materialized as a view.
5. THE Stitch_View SHALL be written in plain SQL and dbt `ref()` calls, with no Custom_Macro.
6. WHEN the Stitch_View is queried, THE Stitch_View SHALL return exactly one row for each distinct combination of satellite primary key and LOAD_DATETIME present in the combined feeds, and zero rows with a duplicate combination.
7. WHEN more than one Stg2_Feed supplies a non-null value for the same payload column for the same key and LOAD_DATETIME, THE Stitch_View SHALL return the value from the feed ranked first in the COALESCE precedence order of the corresponding Old_Project stitch.
8. IF the Old_Project stitch for a satellite cannot be found or defines no COALESCE precedence order for a payload column supplied by more than one Stg2_Feed, THEN THE Rebuild_Project SHALL record that column as unresolved, SHALL NOT choose a precedence order for it, and SHALL report the satellite name and column name.

### Requirement 6: Incremental behavior from AutomateDV only

**User Story:** As a data engineer, I want incrementality to come only from AutomateDV, so that reruns are predictable and there is no watermark state.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL contain zero occurrences of `MAX(DBT_RUN_TS)` or any other query that reads a stored maximum timestamp or high-water mark to filter source rows, across all model files.
2. THE Rebuild_Project SHALL contain zero references to the `from_date` or `to_date` variables across all model files.
3. WHEN a Sat_Model runs and the incoming HASHDIFF equals the latest HASHDIFF stored for the same primary key, THE Sat_Model SHALL insert zero rows for that key.
4. WHEN a Sat_Model runs and the incoming HASHDIFF differs from the latest stored HASHDIFF for the same primary key, THE Sat_Model SHALL insert exactly one new row for that key and SHALL leave all existing rows for that key unchanged.
5. WHEN a Sat_Model runs for a primary key that has no stored row, THE Sat_Model SHALL insert exactly one row for that key.
6. WHEN a Sat_Model runs a second time immediately after a successful first run with no change to source data, THE Sat_Model SHALL insert zero rows and its row count SHALL equal the row count after the first run.
7. IF the target satellite table definition does not include a DBT_RUN_TS column, THEN THE Rebuild_Project SHALL omit DBT_RUN_TS from the corresponding Sat_Model and its stg2 view.
8. IF the target satellite table definition includes a DBT_RUN_TS column, THEN THE Rebuild_Project SHALL populate DBT_RUN_TS in the Sat_Model without using it to filter source rows.

### Requirement 7: Record source labels

**User Story:** As a data analyst, I want RECORD_SOURCE to say only which system a row came from, so that the column is short and consistent across LOBs.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL set RECORD_SOURCE to the literal `OPUS` (uppercase, 4 characters, no prefix, suffix, or delimiter) for every row sourced from OPUS data.
2. WHERE a satellite row is sourced from Maximus data, THE Rebuild_Project SHALL set RECORD_SOURCE to the literal `MAXIMUS` (uppercase, 7 characters, no prefix, suffix, or delimiter).
3. THE Rebuild_Project SHALL contain zero occurrences of any Source_LOB_Table_String in any RECORD_SOURCE expression across all models.
4. THE Rebuild_Project SHALL contain zero occurrences of the `src_record_source_map` parameter across all models.
5. THE Rebuild_Project SHALL define RECORD_SOURCE in the stg2 or stitch layer, with zero RECORD_SOURCE value assignments in any Sat_Model.
6. IF a row is sourced from neither OPUS nor Maximus data, THEN THE Rebuild_Project SHALL fail the build for that model with an error identifying the model and the unrecognized source, and SHALL NOT write a RECORD_SOURCE value other than `OPUS` or `MAXIMUS` to any table.
7. WHEN the Rebuild_Project build completes, THE Rebuild_Project SHALL contain zero rows in any satellite whose RECORD_SOURCE value is NULL, empty, or any value other than `OPUS` or `MAXIMUS`.

### Requirement 8: Hubs, links and staging layers

**User Story:** As a data engineer, I want the layers around the satellites rebuilt consistently, so that every satellite has valid keys and feeds.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL provide, for each Sat_Model, the stg1 staging view, the stg2 view, and the parent hub or link that the Sat_Model references, so that every `ref()` and `source()` in each Sat_Model resolves with zero unresolved-reference errors at dbt compile time.
2. THE Rebuild_Project SHALL load every hub with `automate_dv.hub` and every link with `automate_dv.link`, with zero hubs or links built by any other method.
3. THE Rebuild_Project SHALL compute each primary-key hash with the same hash-key suffix, namespace prefix and hashing function as the sibling LOB projects, so that for 100% of sampled business keys present in both OPUS and MAXIMUS, the OPUS and MAXIMUS rows have identical hash key values.
4. THE Rebuild_Project SHALL set the RECORD_SOURCE column of every hub and link stg2 view to the Record_Source_Label, with no NULL or empty RECORD_SOURCE values.
5. IF a stg2 view needs identity resolution that the Old_Project implemented with a Custom_Macro, THEN THE Rebuild_Project SHALL either implement that resolution in plain SQL that returns the same resolved key as the Old_Project for each sampled input row, or record the stg2 view and the Custom_Macro name as an open item and leave the stg2 view building without the macro.
6. IF a hub or link primary-key hash input column is NULL or an empty string, THEN THE Rebuild_Project SHALL exclude that row from the hub or link load and keep the remaining rows loaded, so that no hub or link contains a hash key derived from a NULL or empty business key.
7. IF a Sat_Model's parent hub or link, stg1 view or stg2 view cannot be provided, THEN THE Rebuild_Project SHALL record the Sat_Model and the missing layer as an open item, so that no Sat_Model is left with an unresolved dependency that is not listed.

### Requirement 9: Column-name consistency with the shared vault

**User Story:** As a data engineer, I want satellite columns to match the shared vault conventions, so that OPUS and MAXIMUS satellites stay comparable.

#### Acceptance Criteria

1. THE Sat_Model SHALL name each payload column identically to the same attribute in every other LOB project that writes the same satellite, applying the rules recorded in `.kiro/steering/modeller-learnings.md` for shared-satellite column names (0 differing names across projects for the same attribute).
2. IF a rule in `.kiro/steering/modeller-learnings.md` conflicts with the column name used by a sibling LOB project, THEN THE Sat_Model SHALL use the name given by the rule in `.kiro/steering/modeller-learnings.md`.
3. THE Sat_Model SHALL list its payload columns in ascending alphabetical order, compared case-insensitively character by character, unless the sibling LOB project that writes the same satellite orders them differently. In that case THE Sat_Model SHALL use the sibling's order.
4. WHEN a payload column name differs from its name in the Old_Project, THE Rebuild_Project SHALL record the old name and the new name for that column, together with the satellite name, in the project README before the Sat_Model is marked complete.
5. IF the project README does not exist when a payload column rename must be recorded, THEN THE Rebuild_Project SHALL create the README containing the rename record and SHALL NOT discard any rename already recorded.

### Requirement 10: Verification by inspection

**User Story:** As a reviewer, I want checks that run without dbt, so that I can confirm compliance locally.

#### Acceptance Criteria

1. THE Rebuild_Project SHALL include a repeatable inspection script or checklist that scans every model file in the Rebuild_Project for Custom_Macro calls, watermark references, `src_record_source_map` references and Source_LOB_Table_String values, and that runs without invoking dbt or connecting to a database.
2. WHEN the inspection runs, THE inspection SHALL scan every model file in the Rebuild_Project and report each violation with the model file path, the 1-based line number, and the violation category (Custom_Macro call, watermark reference, `src_record_source_map` reference, Source_LOB_Table_String value, Sat_Model name not ending in `_op`, or Sat_Model not calling `automate_dv.sat`).
3. WHEN the inspection runs on a compliant Rebuild_Project, THE inspection SHALL report zero violations and indicate a successful result (exit status 0 for a script, or all checklist items marked passed).
4. IF the inspection finds one or more violations, THEN THE inspection SHALL report the total violation count and indicate a failed result (non-zero exit status for a script, or at least one checklist item marked failed).
5. WHEN the inspection runs, THE inspection SHALL confirm that the file name of every Sat_Model ends in `_op` and SHALL report each Sat_Model whose name does not.
6. WHEN the inspection runs, THE inspection SHALL confirm that every Sat_Model calls `automate_dv.sat` and SHALL report each Sat_Model that does not.
7. IF the inspection cannot read a model file or finds no model files in the Rebuild_Project, THEN THE inspection SHALL report an error identifying the file or directory and indicate a failed result instead of reporting zero violations.

## Open Points For Review

1. **Scope:** The Old_Project has 44 standard and 15 augmented satellites, 11 hubs, 13 links and 16 stitch views. This spec assumes all of them are rebuilt. Confirm, or name the subset for a first pass.
2. **Augmented satellites and `ma_sat`:** Augmented satellites that used `ma_sat_multi_source` need `automate_dv.ma_sat`. Confirm whether `automate_dv.ma_sat` counts as "automate sat code". This spec assumes it does.
3. **Suffix scope:** This spec applies `_op` to satellites only. Confirm whether the stg2, stitch, hub and link models also take a suffix.
4. **MAXIMUS label:** This spec assumes `MAXIMUS` appears only where the OPUS partner project reads Maximus-sourced rows. Confirm whether any OPUS partner satellite carries `MAXIMUS`.
5. **DBT_RUN_TS:** With watermarks removed, DBT_RUN_TS has no purpose in this project. Confirm that the target `_op` tables do not need it.
6. **Plumbing macros:** This spec allows `generate_schema_name` and similar helpers. Confirm that `hash.sql`, `location_address_key.sql`, `set_top_indicator.sql` and `timestamp_payload_columns.sql` from the Old_Project should be dropped, with their logic moved into plain SQL.
7. **Existing data:** `_op` tables are new, so a first run is a full load. Confirm whether rows in the old shared satellite tables must be migrated.
