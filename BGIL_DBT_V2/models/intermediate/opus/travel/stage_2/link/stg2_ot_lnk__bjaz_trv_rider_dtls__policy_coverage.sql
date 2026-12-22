{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_COVERAGE: old stg2_lnk_policy_coverage (opus_travel); link-key parts reordered to the fixed order
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
-- Policy leg keyed on the policy number, the same key HUB_POLICY is built on (hub_policy_ref from stage_policy__bjaz_trv_rider_dtls); it was trv_data_no.
{%- set yaml_metadata -%}
source_model: 'stage_policy__bjaz_trv_rider_dtls'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  COVERAGE_HKEY: 'COVERAGE_NK'
  POLICY_COVERAGE_HKEY: 'POLICY_COVERAGE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || hub_policy_ref"
  COVERAGE_NK: "'HUB_COVERAGE|' || ((rider_no))"
  POLICY_COVERAGE_NK: "'LNK_POLICY_COVERAGE|' || hub_policy_ref || '|' || ((rider_no))"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
