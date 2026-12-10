{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_COVERAGE: old stg2_lnk_policy_coverage (opus_travel); link-key parts reordered to the fixed order; old filter folded into the link key: compvisitfamilymember is not null
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_data'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  COVERAGE_HKEY: 'COVERAGE_NK'
  POLICY_COVERAGE_HKEY: 'POLICY_COVERAGE_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || ((policy_ref))"
  COVERAGE_NK: "'HUB_COVERAGE|' || ((policy_ref || '|' || 'TRV_COMPASSIONATE_VISIT'))"
  POLICY_COVERAGE_NK: "case when compvisitfamilymember is not null then 'LNK_POLICY_COVERAGE|' || (policy_ref) || '|' || (policy_ref || '|' || 'TRV_COMPASSIONATE_VISIT') end"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
