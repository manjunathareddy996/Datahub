{#- parse_ts(col): source column (VARCHAR date text) -> timestamp_ntz. Handles DD/MM/YYYY HH24:MI:SS, DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY and DD MON-YYYY (e.g. '25 Apr-2019'),
    then falls back to the default parse for ISO / native values. Unparseable values become NULL.
    The explicit DD/MM formats must stay ahead of the default parse, which would read 01/02/2026 as MM/DD.
    Usage: {{ parse_ts('"PAYMENTDUEDATE"') }} -#}
{% macro parse_ts(col) -%}
{%- set v = "nullif(trim(to_varchar(" ~ col ~ ")), '')" -%}
coalesce(
        try_to_timestamp({{ v }}, 'DD/MM/YYYY HH24:MI:SS'),
        try_to_timestamp({{ v }}, 'DD/MM/YYYY'),
        try_to_timestamp({{ v }}, 'DD-MM-YYYY'),
        try_to_timestamp({{ v }}, 'DD-MON-YY'),
        try_to_timestamp({{ v }}, 'DD MON-YYYY'),
        try_to_timestamp({{ v }})
    )
{%- endmacro %}
