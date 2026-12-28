{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_FIN_RECEIPT, FINANCIAL_TRANSACTION grain, one row per FINANCIAL_TRANSACTION_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per FINANCIAL_TRANSACTION_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_fin_receipt_opus_trv
--       MAXIMUS = sat_fin_receipt_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * FINANCIAL_TRANSACTION_SYSTEM_HKEY = hash(FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. FINANCIAL_TRANSACTION_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'AMOUNT_RECEIVED',
    'COLLECTION_DATE',
    'INSTRUMENT_DATE',
    'PAYMENT_GATEWAY_REFERENCE',
    'PORTAL_PAYMENT_MODE_CODE',
    'REALISATION_DATE',
    'RECEIPT_DATE',
    'RECEIPT_NUMBER',
    'RECEIPT_TYPE'
] -%}
{%- set ts_columns = ['INSTRUMENT_DATE'] -%}
{%- set date_columns = [] -%}
{%- set sources = [
    {'model': 'sat_fin_receipt_opus_trv', 'system': 'OPUS', 'columns': ['AMOUNT_RECEIVED', 'INSTRUMENT_DATE', 'PAYMENT_GATEWAY_REFERENCE', 'RECEIPT_NUMBER']},
    {'model': 'sat_fin_receipt_maxi_trv', 'system': 'MAXIMUS', 'columns': ['AMOUNT_RECEIVED', 'PAYMENT_GATEWAY_REFERENCE', 'REALISATION_DATE', 'RECEIPT_DATE', 'RECEIPT_NUMBER', 'RECEIPT_TYPE', 'COLLECTION_DATE', 'PORTAL_PAYMENT_MODE_CODE']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        FINANCIAL_TRANSACTION_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c in s.columns %}
        {{ c }},
        {%- else %}
        cast(null as varchar) as {{ c }},
        {%- endif %}
        {%- endfor %}
        LOAD_DATETIME,
        {{ loop.index }} as SOURCE_RANK
    from {{ ref(s.model) }}
    qualify row_number() over (partition by FINANCIAL_TRANSACTION_HKEY order by LOAD_DATETIME desc) = 1
),
{%- endfor %}
unioned as (
    {%- for s in sources %}
    select * from src_{{ loop.index }}
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
),
stitched as (
    select
        FINANCIAL_TRANSACTION_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by FINANCIAL_TRANSACTION_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['FINANCIAL_TRANSACTION_HKEY', 'SOURCE_SYSTEM'], alias='FINANCIAL_TRANSACTION_SYSTEM_HKEY') }},
    FINANCIAL_TRANSACTION_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {%- if c in date_columns %}
    ({{ parse_ts(c) }})::date as {{ c }},
    {%- elif c in ts_columns %}
    {{ parse_ts(c) }} as {{ c }},
    {%- else %}
    {{ c }},
    {%- endif %}
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
