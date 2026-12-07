{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL stage() pass for stitch_policy_header -- serves SAT_POLICY_HEADER.
-- POLICY_HKEY hashed once here (namespaced: 'HUB_POLICY|' || raw key).

{%- set yaml_metadata -%}
source_model: 'stitch_policy_header'
hashed_columns:
  POLICY_HKEY: 'POLICY_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'MASTER_POLICY_REFERENCE'
      - 'POLICY_REFERENCE_NUMBER'
      - 'POLICY_TERM'
      - 'RISK_EXPIRY_DATE'
      - 'RISK_INCEPTION_DATE'
derived_columns:
  POLICY_NK: "'HUB_POLICY|' || PARENT_BK"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
{%- endset -%}

{% set metadata_dict = fromyaml(yaml_metadata) %}

{#-- Stamp DBT_RUN_TS = run timestamp in IST (frozen run_started_at, UTC->Asia/Kolkata). var('to_date') overrides. --#}
{%- set run_ts_utc = run_started_at.strftime('%Y-%m-%d %H:%M:%S') -%}
{%- if var('to_date', none) is not none -%}
    {%- set dbt_run_ts_expr = "CAST('" ~ var('to_date') ~ "' AS TIMESTAMP_NTZ)" -%}
{%- else -%}
    {%- set dbt_run_ts_expr = "CAST(CONVERT_TIMEZONE('UTC','Asia/Kolkata', '" ~ run_ts_utc ~ "'::timestamp_ntz) AS TIMESTAMP_NTZ)" -%}
{%- endif -%}

{#-- Capture stage() output and replace its final SELECT to append DBT_RUN_TS --#}
{%- set stage_sql -%}
{{ automate_dv.stage(include_source_columns=true,
                      source_model=metadata_dict['source_model'],
                      hashed_columns=metadata_dict['hashed_columns'],
                      derived_columns=metadata_dict['derived_columns']) }}
{%- endset -%}

{#-- stitch_incremental emits every column as text; RISK_* dates are cast to TIMESTAMP_NTZ here, AFTER the
     HASHDIFF CTE, so the hash is unchanged. Plain cast (no TRY_TO_*): a bad value fails the run. --#}
{%- set ts_replace = "* REPLACE (RISK_EXPIRY_DATE::timestamp_ntz AS RISK_EXPIRY_DATE, RISK_INCEPTION_DATE::timestamp_ntz AS RISK_INCEPTION_DATE)" -%}
{{ stage_sql | replace("SELECT * FROM columns_to_select", "SELECT " ~ ts_replace ~ ", " ~ dbt_run_ts_expr ~ " AS DBT_RUN_TS FROM columns_to_select") }}
