{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_DOCUMENT_DEFINITION, DOCUMENT grain, one row per DOCUMENT_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per DOCUMENT_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_document_definition_opus_prtnr
--       MAXIMUS = sat_document_definition_maxi_prtnr, sat_document_definition_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * DOCUMENT_SYSTEM_HKEY = hash(DOCUMENT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. DOCUMENT_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'COURIER_NAME',
    'DOCUMENTFORMAT',
    'DOCUMENT_CATEGORY',
    'DOCUMENT_DETAILS_TEXT',
    'DOCUMENT_NAME',
    'DOCUMENT_REFERENCE_NUMBER',
    'DOCUMENT_STATUS',
    'DOCUMENT_TYPE',
    'EXPIRY_DATE',
    'ISSUE_DATE',
    'PROOF_OF_DELIVERY_NUMBER',
    'RECEIVED_DATE',
    'SENDER_NAME',
    'SOURCE_CHANNEL',
    'SPECIAL_ENCLOSURES_DETAILS',
    'SPECIAL_ENCLOSURES_INDICATOR',
    'STORAGE_REFERENCE',
    'VERIFICATIONSTATUS'
] -%}
{%- set ts_columns = ['EXPIRY_DATE', 'RECEIVED_DATE'] -%}
{%- set date_columns = [] -%}
{%- set sources = [
    {'model': 'sat_document_definition_opus_prtnr', 'system': 'OPUS', 'columns': ['DOCUMENT_CATEGORY', 'DOCUMENTFORMAT', 'DOCUMENT_NAME', 'DOCUMENT_REFERENCE_NUMBER', 'DOCUMENT_STATUS', 'DOCUMENT_TYPE', 'EXPIRY_DATE', 'STORAGE_REFERENCE', 'VERIFICATIONSTATUS']},
    {'model': 'sat_document_definition_maxi_prtnr', 'system': 'MAXIMUS', 'columns': ['DOCUMENT_NAME', 'DOCUMENT_TYPE', 'ISSUE_DATE']},
    {'model': 'sat_document_definition_maxi_trv', 'system': 'MAXIMUS', 'columns': ['COURIER_NAME', 'DOCUMENT_DETAILS_TEXT', 'DOCUMENT_NAME', 'DOCUMENT_REFERENCE_NUMBER', 'DOCUMENT_TYPE', 'ISSUE_DATE', 'PROOF_OF_DELIVERY_NUMBER', 'RECEIVED_DATE', 'SENDER_NAME', 'SOURCE_CHANNEL', 'SPECIAL_ENCLOSURES_DETAILS', 'SPECIAL_ENCLOSURES_INDICATOR']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        DOCUMENT_HKEY,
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
    qualify row_number() over (partition by DOCUMENT_HKEY order by LOAD_DATETIME desc) = 1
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
        DOCUMENT_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by DOCUMENT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by DOCUMENT_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by DOCUMENT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['DOCUMENT_HKEY', 'SOURCE_SYSTEM'], alias='DOCUMENT_SYSTEM_HKEY') }},
    DOCUMENT_HKEY,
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
