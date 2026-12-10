{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_LNK_ROLE_PROVIDER, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_lnk_role_provider_opus_prtnr
--       MAXIMUS = sat_lnk_role_provider_maxi_prtnr
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. PARTY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'DEEMPANELMENTDATE',
    'DELISTINGDATE',
    'DELISTINGINDICATOR',
    'EMPANELMENT_DATE',
    'EMPANELMENT_STATUS',
    'EVALUATIONDATE',
    'ICUNURSECOUNT',
    'MOUREFERENCE',
    'MOU_STATUS',
    'NABHACCREDITEDINDICATOR',
    'NETWORK_INDICATOR',
    'NURSETOBEDRATIO',
    'NURSE_TO_PATIENT_RATIO',
    'PREFERRED_PROVIDER_INDICATOR',
    'PROVIDERCATEGORY',
    'PROVIDER_CODE',
    'PROVIDER_TYPE',
    'RE_EMPANELMENT_DUE_DATE',
    'SERVICESCOPEDESCRIPTION',
    'SPECIALISATION',
    'SUPPLIER_ID'
] -%}
{%- set sources = [
    {'model': 'sat_lnk_role_provider_opus_prtnr', 'system': 'OPUS', 'columns': ['EMPANELMENT_DATE', 'EMPANELMENT_STATUS', 'NETWORK_INDICATOR', 'PREFERRED_PROVIDER_INDICATOR', 'PROVIDER_TYPE', 'RE_EMPANELMENT_DUE_DATE', 'SPECIALISATION', 'SUPPLIER_ID']},
    {'model': 'sat_lnk_role_provider_maxi_prtnr', 'system': 'MAXIMUS', 'columns': ['DEEMPANELMENTDATE', 'DELISTINGDATE', 'DELISTINGINDICATOR', 'EMPANELMENT_DATE', 'EVALUATIONDATE', 'ICUNURSECOUNT', 'MOUREFERENCE', 'MOU_STATUS', 'NABHACCREDITEDINDICATOR', 'NURSETOBEDRATIO', 'NURSE_TO_PATIENT_RATIO', 'PROVIDERCATEGORY', 'PROVIDER_CODE', 'PROVIDER_TYPE', 'SERVICESCOPEDESCRIPTION', 'SPECIALISATION']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        PARTY_HKEY,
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
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc) = 1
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
        PARTY_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by PARTY_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by PARTY_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['PARTY_HKEY', 'SOURCE_SYSTEM'], alias='PARTY_SYSTEM_HKEY') }},
    PARTY_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
