{{ config(materialized='view') }}

-- PARTNER STANDARD-MODEL stage() pass for stitch_common_address -- serves SAT_COMMON_ADDRESS.
-- LOCATION_HKEY hashed once here (namespaced: 'HUB_LOCATION|' || raw key).

{%- set yaml_metadata -%}
source_model: 'stitch_common_address'
hashed_columns:
  LOCATION_HKEY: 'LOCATION_NK'
  HASHDIFF:
    is_hashdiff: true
    columns:
      - 'ADDRESS_LINE_1'
      - 'ADDRESS_LINE_2'
      - 'ADDRESS_LINE_3'
      - 'BUILDING_NAME'
      - 'CITY'
      - 'COUNTRY_CODE'
      - 'COUNTRY_NAME'
      - 'DOOR_NUMBER'
      - 'POSTAL_CODE'
      - 'STATE_NAME'
      - 'STREET_NAME'
derived_columns:
  LOCATION_NK: "'HUB_LOCATION|' || PARENT_BK"
  LOAD_DATETIME: 'INC_JOB_UPDATED_AT'
  ADDRESS_VARIANT: "IFF(ADDRESS_LINE_1 IS NULL AND ADDRESS_LINE_2 IS NULL AND ADDRESS_LINE_3 IS NULL, NULL, TO_JSON(OBJECT_CONSTRUCT(REGEXP_REPLACE(RECORD_SOURCE, 'OPUS_PARTNER_', ''), ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(ADDRESS_LINE_1, ADDRESS_LINE_2, ADDRESS_LINE_3), ', '))))"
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
