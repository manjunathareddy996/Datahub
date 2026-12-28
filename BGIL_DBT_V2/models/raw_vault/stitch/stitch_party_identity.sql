{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_PARTY_IDENTITY, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_party_identity_opus_prtnr, sat_party_identity_opus_trv
--       MAXIMUS = sat_party_identity_maxi_prtnr, sat_party_identity_maxi_trv
--     Within a system, priority = position in `sources` (first listed = top; = old union order). Each column takes
--     the first non-null value in that order; if the top source later gets a value, it takes over.
--     Opus and Maximus values are NEVER mixed: a party/key in both systems gets two rows.
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * PARTY_SYSTEM_HKEY = hash(PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system row
--     is versioned on its own. PARTY_HKEY is carried as a plain column for joins to the parent.
--   * LOAD_DATETIME = max LOAD_DATETIME of the contributing LOB-sat rows of THAT system for the key,
--     never current_timestamp.
--   * DATE_OF_BIRTH is a DATE: each source value goes through parse_ts (text or timestamp; unparseable -> NULL), then ::date.
-- Date columns are typed here, once, on the merged row: ts_columns -> TIMESTAMP_NTZ and date_columns (dates of birth)
-- -> DATE, both via parse_ts (DD/MM/YYYY, DD-MM-YYYY, DD-MON-YY, ISO; unparseable -> NULL).
{%- set payload = [
    'AGE',
    'BENEFICIARYNAMELIST',
    'BLOCKUNBLOCKSTATUS',
    'CLAIMAPPLICANTDATEOFBIRTH',
    'CLAIMAPPLICANTNAME',
    'CLAIMAPPLICANTSALUTATION',
    'COUNTRYOFCITIZENSHIP',
    'COUNTRY_OF_BIRTH',
    'COUNTRY_OF_RESIDENCE',
    'CREATED_BY_USER_REFERENCE',
    'DATE_OF_BIRTH',
    'DATE_OF_DEATH',
    'FIRST_NAME',
    'GENDER_CODE',
    'GUARDIAN_NAME',
    'LAST_NAME',
    'MIDDLE_NAME',
    'NAME_SUFFIX',
    'NATIONALITY',
    'PARTYENDDATE',
    'PARTYREMARKS',
    'PARTYSHORTNAME',
    'PARTY_COUNTRY',
    'PARTY_DISPLAY_NAME',
    'PARTY_FULL_NAME',
    'PARTY_LEGAL_NAME',
    'PARTY_ORIGINATION_DATE',
    'PARTY_STATUS',
    'PARTY_SUB_TYPE_CODE',
    'PARTY_TYPE_CODE',
    'PLACEOFBIRTH',
    'RECORDEFFECTIVEDATE',
    'RECORDENDDATE',
    'RECORD_LAST_MODIFIED_DATE',
    'SALUTATION',
    'SOURCELASTMODIFIEDDATE',
    'SOURCE_REFERENCE_CODE',
    'STATUSREASONOTHERDETAIL',
    'TITLE_CODE'
] -%}
{%- set ts_columns = ['DATE_OF_DEATH', 'PARTYENDDATE', 'PARTY_ORIGINATION_DATE', 'RECORDEFFECTIVEDATE', 'RECORDENDDATE', 'SOURCELASTMODIFIEDDATE'] -%}
{%- set date_columns = ['CLAIMAPPLICANTDATEOFBIRTH'] -%}
{%- set sources = [
    {'model': 'sat_party_identity_opus_prtnr', 'system': 'OPUS', 'columns': ['AGE', 'DATE_OF_BIRTH', 'DATE_OF_DEATH', 'FIRST_NAME', 'GENDER_CODE', 'LAST_NAME', 'MIDDLE_NAME', 'NAME_SUFFIX', 'NATIONALITY', 'PARTY_DISPLAY_NAME', 'PARTY_FULL_NAME', 'PARTY_LEGAL_NAME', 'PARTYSHORTNAME', 'PARTY_STATUS', 'PARTY_TYPE_CODE', 'PLACEOFBIRTH', 'SALUTATION']},
    {'model': 'sat_party_identity_opus_trv', 'system': 'OPUS', 'columns': ['AGE', 'DATE_OF_BIRTH', 'FIRST_NAME', 'GENDER_CODE', 'LAST_NAME', 'MIDDLE_NAME', 'PARTY_FULL_NAME', 'PARTY_LEGAL_NAME', 'TITLE_CODE']},
    {'model': 'sat_party_identity_maxi_prtnr', 'system': 'MAXIMUS', 'columns': ['AGE', 'COUNTRY_OF_BIRTH', 'COUNTRY_OF_RESIDENCE', 'DATE_OF_BIRTH', 'DATE_OF_DEATH', 'FIRST_NAME', 'GENDER_CODE', 'LAST_NAME', 'MIDDLE_NAME', 'NATIONALITY', 'PARTY_FULL_NAME', 'PARTY_LEGAL_NAME', 'PARTY_ORIGINATION_DATE', 'PARTY_STATUS', 'PARTY_SUB_TYPE_CODE', 'PARTY_TYPE_CODE', 'SALUTATION', 'BENEFICIARYNAMELIST', 'BLOCKUNBLOCKSTATUS', 'CLAIMAPPLICANTDATEOFBIRTH', 'CLAIMAPPLICANTNAME', 'CLAIMAPPLICANTSALUTATION', 'COUNTRYOFCITIZENSHIP', 'PARTYENDDATE', 'PARTYREMARKS', 'RECORDEFFECTIVEDATE', 'RECORDENDDATE', 'SOURCELASTMODIFIEDDATE', 'STATUSREASONOTHERDETAIL']},
    {'model': 'sat_party_identity_maxi_trv', 'system': 'MAXIMUS', 'columns': ['AGE', 'COUNTRY_OF_BIRTH', 'COUNTRY_OF_RESIDENCE', 'DATE_OF_BIRTH', 'FIRST_NAME', 'GENDER_CODE', 'LAST_NAME', 'MIDDLE_NAME', 'NATIONALITY', 'PARTY_FULL_NAME', 'PARTY_LEGAL_NAME', 'PARTY_STATUS', 'PARTY_SUB_TYPE_CODE', 'PARTY_TYPE_CODE', 'SALUTATION', 'CREATED_BY_USER_REFERENCE', 'GUARDIAN_NAME', 'PARTY_COUNTRY', 'RECORD_LAST_MODIFIED_DATE', 'SOURCE_REFERENCE_CODE']}
] %}
with
{%- for s in sources %}
src_{{ loop.index }} as (
    select
        PARTY_HKEY,
        '{{ s.system }}' as SOURCE_SYSTEM,
        {%- for c in payload %}
        {%- if c == 'DATE_OF_BIRTH' and c in s.columns %}
        ({{ parse_ts(c) }})::date as {{ c }},
        {%- elif c == 'DATE_OF_BIRTH' %}
        cast(null as date) as {{ c }},
        {%- elif c in s.columns %}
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
