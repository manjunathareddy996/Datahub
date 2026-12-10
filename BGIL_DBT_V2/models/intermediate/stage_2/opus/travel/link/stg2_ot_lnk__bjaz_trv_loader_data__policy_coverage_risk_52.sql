{{ config(materialized='view') }}
-- stg2 for LNK_POLICY_COVERAGE_RISK: old stg2_lnk_policy_coverage_risk (opus_travel); link-key parts reordered to the fixed order; old filter folded into the link key: lossofcheckedbaggage is not null and member2name is not null
-- Hub-key and link-key expressions copied from the old build (resolved down to this source).
-- A NULL key hashes to NULL and automate_dv.link drops the row.
{%- set yaml_metadata -%}
source_model: 'stg_ot__bjaz_trv_loader_data'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  COVERAGE_HKEY: 'COVERAGE_NK'
  RISK_OBJECT_HKEY: 'RISK_OBJECT_NK'
  POLICY_COVERAGE_RISK_HKEY: 'POLICY_COVERAGE_RISK_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  POLICY_NK: "'HUB_POLICY|' || ((policy_ref))"
  COVERAGE_NK: "'HUB_COVERAGE|' || ((policy_ref || '|' || 'TRV_CHECKED_BAGGAGE_LOSS'))"
  RISK_OBJECT_NK: "'HUB_RISK_OBJECT|' || ((policy_ref || '|MEMBER2'))"
  POLICY_COVERAGE_RISK_NK: "case when lossofcheckedbaggage is not null and member2name is not null then 'LNK_POLICY_COVERAGE_RISK|' || (policy_ref) || '|' || (policy_ref || '|' || 'TRV_CHECKED_BAGGAGE_LOSS') || '|' || (policy_ref || '|MEMBER2') end"
  LOAD_DATETIME: "INC_JOB_UPDATED_AT"
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
