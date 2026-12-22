{{ config(materialized='view') }}
-- stg2 for HUB_POLICY: OCP_POLICY_BASES, the only Opus leg of HUB_POLICY.
-- Business key = POLICY_REF (the policy number, e.g. OG-...), not CONTRACT_ID. Normalised upper(trim()).
-- Only TOP_INDICATOR = 'Y' rows feed the hub: other rows (and a NULL POLICY_REF) get a NULL business key,
-- which hashes to NULL, and automate_dv.hub drops NULL keys.
{%- set yaml_metadata -%}
source_model: 'stg_op__ocp_policy_bases'
hashed_columns:
  POLICY_HKEY: 'PARENT_NK'
derived_columns:
  DBT_RUN_TS: "{{ dbt_run_ts() }}"
  PARENT_BK: "case when top_indicator = 'Y' then upper(trim(policy_ref)) end"
  PARENT_NK: "case when top_indicator = 'Y' then 'HUB_POLICY|' || (upper(trim(policy_ref))) end"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  RECORD_SOURCE: '!OPUS'
{%- endset -%}
{% set metadata_dict = fromyaml(yaml_metadata) %}
{{ automate_dv.stage(include_source_columns=false,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
