{{ config(materialized='view') }}
-- RAW VAULT STITCH for the merged SAT_PARTY_ORGANISATION_PROFILE, PARTY grain, one row per PARTY_HKEY PER SYSTEM.
-- Plain SQL: no custom macro, no watermark.
--   * Sources are the LOB sats. Each gives its LATEST row per PARTY_HKEY (read in full every run).
--   * Coalesce happens ONLY within the same system:
--       OPUS    = sat_party_organisation_profile_opus_prtnr
--       MAXIMUS = sat_party_organisation_profile_maxi_prtnr, sat_party_organisation_profile_maxi_trv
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
    'ALTERNATELOCATIONDETAILS',
    'ANNUAL_TURNOVER',
    'BUSINESSSECTORCODE',
    'BUSINESS_DESCRIPTION',
    'BUSINESS_REGISTRATION_DATE',
    'BUSINESS_REGISTRATION_NUMBER',
    'BUSINESS_TYPE_CODE',
    'CLIENTGEOGRAPHY',
    'COORDINATINGOFFICEADDRESS',
    'CREDITLIMITCINNUMBER',
    'DATE_OF_INCORPORATION',
    'DEDICATEDSTAFFCOUNTFORINSURER',
    'DEDICATEDTEAMLEADERCOUNTFORINSURER',
    'GOVERNMENTBODYTYPE',
    'GROUP_NAME',
    'INDUSTRY_CODE',
    'INDUSTRY_DESCRIPTION',
    'INFRASTRUCTURE_SUB_SECTOR',
    'LEGAL_CONSTITUTION_TYPE',
    'MSME_CATEGORY',
    'MSME_INDICATOR',
    'NATURE_OF_BUSINESS',
    'NIC_CODE',
    'NUMBEROFEMPLOYEES',
    'OTHERRELATEDENTITIES',
    'OTHER_INDUSTRY_TYPE_DESCRIPTION',
    'OWNERSHIPTYPE',
    'PAID_UP_CAPITAL',
    'PARENT_ENTITY_NAME',
    'REGISTERED_BUSINESS_TRUST_INDICATOR',
    'REGISTERED_COMPANY_DECLARED_INDICATOR',
    'REGISTERED_COMPANY_INDICATOR',
    'REPRESENTED_BUSINESS_NAME',
    'TOTALTEAMLEADERCOUNT',
    'TOTALTEAMSTRENGTH',
    'TRADE_NAME',
    'YEAROFESTABLISHMENT'
] -%}
{%- set sources = [
    {'model': 'sat_party_organisation_profile_opus_prtnr', 'system': 'OPUS', 'columns': ['ANNUAL_TURNOVER', 'DATE_OF_INCORPORATION', 'GROUP_NAME', 'INDUSTRY_DESCRIPTION', 'LEGAL_CONSTITUTION_TYPE', 'MSME_INDICATOR', 'PAID_UP_CAPITAL', 'PARENT_ENTITY_NAME']},
    {'model': 'sat_party_organisation_profile_maxi_prtnr', 'system': 'MAXIMUS', 'columns': ['ANNUAL_TURNOVER', 'BUSINESS_REGISTRATION_NUMBER', 'DATE_OF_INCORPORATION', 'GROUP_NAME', 'INDUSTRY_CODE', 'INDUSTRY_DESCRIPTION', 'LEGAL_CONSTITUTION_TYPE', 'MSME_CATEGORY', 'MSME_INDICATOR', 'NATURE_OF_BUSINESS', 'NUMBEROFEMPLOYEES', 'PAID_UP_CAPITAL', 'PARENT_ENTITY_NAME', 'ALTERNATELOCATIONDETAILS', 'BUSINESS_DESCRIPTION', 'BUSINESSSECTORCODE', 'CLIENTGEOGRAPHY', 'COORDINATINGOFFICEADDRESS', 'CREDITLIMITCINNUMBER', 'DEDICATEDSTAFFCOUNTFORINSURER', 'DEDICATEDTEAMLEADERCOUNTFORINSURER', 'GOVERNMENTBODYTYPE', 'INFRASTRUCTURE_SUB_SECTOR', 'OTHERRELATEDENTITIES', 'OWNERSHIPTYPE', 'REGISTERED_BUSINESS_TRUST_INDICATOR', 'REGISTERED_COMPANY_INDICATOR', 'REPRESENTED_BUSINESS_NAME', 'TOTALTEAMLEADERCOUNT', 'TOTALTEAMSTRENGTH', 'YEAROFESTABLISHMENT']},
    {'model': 'sat_party_organisation_profile_maxi_trv', 'system': 'MAXIMUS', 'columns': ['ANNUAL_TURNOVER', 'BUSINESS_REGISTRATION_DATE', 'BUSINESS_REGISTRATION_NUMBER', 'BUSINESS_TYPE_CODE', 'DATE_OF_INCORPORATION', 'INDUSTRY_CODE', 'INFRASTRUCTURE_SUB_SECTOR', 'LEGAL_CONSTITUTION_TYPE', 'MSME_CATEGORY', 'MSME_INDICATOR', 'NATURE_OF_BUSINESS', 'NIC_CODE', 'OTHER_INDUSTRY_TYPE_DESCRIPTION', 'PAID_UP_CAPITAL', 'PARENT_ENTITY_NAME', 'REGISTERED_BUSINESS_TRUST_INDICATOR', 'REGISTERED_COMPANY_DECLARED_INDICATOR', 'TRADE_NAME']}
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
    qualify row_number() over (partition by PARTY_HKEY order by LOAD_DATETIME desc, HASHDIFF desc) = 1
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
