{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_CLAIM_HEADER, CLAIM grain, one row per CLAIM_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per CLAIM_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       MAXIMUS = sat_claim_header_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * CLAIM_SYSTEM_HKEY = hash(CLAIM_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. CLAIM_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
{%- set payload = [
    'ADD_ON_COVERS_CLAIMED',
    'CATASTROPHE_CODE',
    'CERTIFICATE_OF_INSURANCE_STATUS',
    'CLAIM_CATEGORY',
    'CLAIM_CLOSE_REASON',
    'CLAIM_HANDLER_REFERENCE',
    'CLAIM_LOCATION_CODE',
    'CLAIM_REFERENCE_NUMBER',
    'CLAIM_STATE',
    'CLAIM_STATUS',
    'CLAIM_SUB_STATUS',
    'CLAIM_TYPE',
    'CLONE_TYPE',
    'HANDLING_ORG_UNIT_CODE',
    'HEAD_OFFICE_ORG_UNIT_CODE',
    'INTIMATED_BY_ROLE',
    'INTIMATION_CHANNEL',
    'LOSS_CAUSE_DESCRIPTION',
    'LOSS_DATE',
    'NOTIFICATION_DATE',
    'PRIMARY_CAUSE_OF_LOSS_CODE',
    'PRIMARY_CAUSE_OF_LOSS_DESCRIPTION',
    'PRIORITY_CODE',
    'REGISTRATION_DATE',
    'REGISTRATION_ORG_UNIT_CODE',
    'REGISTRATION_TIME',
    'REOPENING_TYPE',
    'ROADSIDE_ASSISTANCE_REQUIRED_INDICATOR',
    'SECONDARY_CAUSE_OF_LOSS_CODE',
    'SECONDARY_CAUSE_OF_LOSS_DESCRIPTION'
] -%}
{%- set sources = [
    {'model': 'sat_claim_header_maxi_trv', 'system': 'MAXIMUS', 'columns': ['CATASTROPHE_CODE', 'CLAIM_CATEGORY', 'CLAIM_HANDLER_REFERENCE', 'CLAIM_REFERENCE_NUMBER', 'CLAIM_STATUS', 'CLAIM_SUB_STATUS', 'CLAIM_TYPE', 'HANDLING_ORG_UNIT_CODE', 'INTIMATED_BY_ROLE', 'INTIMATION_CHANNEL', 'LOSS_DATE', 'NOTIFICATION_DATE', 'PRIORITY_CODE', 'REGISTRATION_DATE', 'ADD_ON_COVERS_CLAIMED', 'CERTIFICATE_OF_INSURANCE_STATUS', 'CLAIM_CLOSE_REASON', 'CLAIM_LOCATION_CODE', 'CLAIM_STATE', 'CLONE_TYPE', 'HEAD_OFFICE_ORG_UNIT_CODE', 'LOSS_CAUSE_DESCRIPTION', 'PRIMARY_CAUSE_OF_LOSS_CODE', 'PRIMARY_CAUSE_OF_LOSS_DESCRIPTION', 'REGISTRATION_ORG_UNIT_CODE', 'REGISTRATION_TIME', 'REOPENING_TYPE', 'ROADSIDE_ASSISTANCE_REQUIRED_INDICATOR', 'SECONDARY_CAUSE_OF_LOSS_CODE', 'SECONDARY_CAUSE_OF_LOSS_DESCRIPTION']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        CLAIM_HKEY,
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
    qualify row_number() over (partition by CLAIM_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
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
        CLAIM_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by CLAIM_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by CLAIM_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by CLAIM_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['CLAIM_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_SYSTEM_HKEY') }},
    CLAIM_HKEY,
    SOURCE_SYSTEM,
    {%- for c in payload %}
    {{ c }},
    {%- endfor %}
    {{ automate_dv.hash(columns=payload, alias='HASHDIFF', is_hashdiff=true) }},
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from one_row_per_system
