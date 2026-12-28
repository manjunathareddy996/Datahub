{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_RISK_PERSON_INSURED, RISK_OBJECT grain, one row per RISK_OBJECT_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per RISK_OBJECT_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_risk_person_insured_opus_trv
--       MAXIMUS = sat_risk_person_insured_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * RISK_OBJECT_SYSTEM_HKEY = hash(RISK_OBJECT_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. RISK_OBJECT_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'ALCOHOL_USE_INDICATOR',
    'DATE_OF_BIRTH',
    'EMPLOYEE_NUMBER',
    'GENDER',
    'GOOD_HEALTH_DECLARATION_INDICATOR',
    'INSURED_MEMBER_NAME',
    'INSURED_SAME_AS_POLICYHOLDER_INDICATOR',
    'MEDICAL_CHECK_REQUIRED_INDICATOR',
    'MEMBER_TYPE',
    'NOMINEE_DETAILS',
    'OTHER_INSURANCE_HELD_DETAIL',
    'PREVIOUS_CLAIM_DECLARATION_DETAIL',
    'PRE_EXISTING_DISEASE_DESCRIPTION',
    'PRE_EXISTING_DISEASE_INDICATOR',
    'RECREATIONAL_DRUG_USE_INDICATOR',
    'RELATIONSHIP_TO_PRIMARY_INSURED',
    'RELATIONSHIP_TO_PROPOSER',
    'SMOKER_INDICATOR'
] -%}
{%- set ts_columns = [] -%}
{%- set date_columns = ['DATE_OF_BIRTH'] -%}
{%- set sources = [
    {'model': 'sat_risk_person_insured_opus_trv', 'system': 'OPUS', 'columns': ['GENDER', 'INSURED_MEMBER_NAME', 'PRE_EXISTING_DISEASE_DESCRIPTION', 'RELATIONSHIP_TO_PROPOSER', 'DATE_OF_BIRTH']},
    {'model': 'sat_risk_person_insured_maxi_trv', 'system': 'MAXIMUS', 'columns': ['INSURED_MEMBER_NAME', 'MEMBER_TYPE', 'PRE_EXISTING_DISEASE_DESCRIPTION', 'PRE_EXISTING_DISEASE_INDICATOR', 'SMOKER_INDICATOR', 'ALCOHOL_USE_INDICATOR', 'EMPLOYEE_NUMBER', 'GOOD_HEALTH_DECLARATION_INDICATOR', 'INSURED_SAME_AS_POLICYHOLDER_INDICATOR', 'MEDICAL_CHECK_REQUIRED_INDICATOR', 'NOMINEE_DETAILS', 'OTHER_INSURANCE_HELD_DETAIL', 'PREVIOUS_CLAIM_DECLARATION_DETAIL', 'RECREATIONAL_DRUG_USE_INDICATOR', 'RELATIONSHIP_TO_PRIMARY_INSURED']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        RISK_OBJECT_HKEY,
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
    qualify row_number() over (partition by RISK_OBJECT_HKEY order by LOAD_DATETIME desc) = 1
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
        RISK_OBJECT_HKEY,
        SOURCE_SYSTEM,
        {%- for c in payload %}
        first_value({{ c }}) ignore nulls over (
            partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK
            rows between unbounded preceding and unbounded following
        ) as {{ c }},
        {%- endfor %}
        max(LOAD_DATETIME) over (partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM) as LOAD_DATETIME,
        SOURCE_RANK
    from unioned
),
one_row_per_system as (
    select * from stitched
    qualify row_number() over (partition by RISK_OBJECT_HKEY, SOURCE_SYSTEM order by SOURCE_RANK) = 1
)
select
    {{ automate_dv.hash(columns=['RISK_OBJECT_HKEY', 'SOURCE_SYSTEM'], alias='RISK_OBJECT_SYSTEM_HKEY') }},
    RISK_OBJECT_HKEY,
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
