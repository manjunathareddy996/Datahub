{#- DBT_RUN_TS: the timestamp of the dbt run, in IST (frozen run_started_at, UTC -> Asia/Kolkata).
    var('to_date') overrides it. Stamped once per run on every hub, link and sat so a row shows when the
    model that loaded it ran. Same expression as the old BGIL_DBT builds. -#}
{% macro dbt_run_ts() -%}
{%- set run_ts_utc = run_started_at.strftime('%Y-%m-%d %H:%M:%S') -%}
{%- if var('to_date', none) is not none -%}
CAST('{{ var('to_date') }}' AS TIMESTAMP_NTZ)
{%- else -%}
CAST(CONVERT_TIMEZONE('UTC','Asia/Kolkata', '{{ run_ts_utc }}'::timestamp_ntz) AS TIMESTAMP_NTZ)
{%- endif -%}
{%- endmacro %}
