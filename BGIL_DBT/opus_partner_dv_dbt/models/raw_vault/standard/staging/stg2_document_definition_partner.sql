{{ config(materialized='view') }}

-- PARTNER+KYC STANDARD-MODEL stage() pass for stitch_document_definition -- serves SAT_DOCUMENT_DEFINITION.
-- DOCUMENT_HKEY hashed once here (namespaced: 'HUB_DOCUMENT|' || raw key), same as the old per-table stg2s.
-- EXPIRY_DATE is a DATE in stg_ but stitch_incremental emits every column as text, so it is cast back to DATE here
-- (the derived column replaces the source column, and HASHDIFF is computed on the DATE).

{%- set yaml_metadata -%}
source_model: 'stitch_document_definition'
hashed_columns:
  DOCUMENT_HKEY: 'DOCUMENT_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'DOCUMENT_CATEGORY'
      - 'DOCUMENTFORMAT'
      - 'DOCUMENT_NAME'
      - 'DOCUMENT_REFERENCE_NUMBER'
      - 'DOCUMENT_STATUS'
      - 'DOCUMENT_TYPE'
      - 'EXPIRY_DATE'
      - 'STORAGE_REFERENCE'
      - 'VERIFICATIONSTATUS'
derived_columns:
  DOCUMENT_NK: "'HUB_DOCUMENT|' || PARENT_BK"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  EXPIRY_DATE: 'TRY_TO_DATE(EXPIRY_DATE)'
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

{{ stage_sql | replace("SELECT * FROM columns_to_select", "SELECT *, " ~ dbt_run_ts_expr ~ " AS DBT_RUN_TS FROM columns_to_select") }}
