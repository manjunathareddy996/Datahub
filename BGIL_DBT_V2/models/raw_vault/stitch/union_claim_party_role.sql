{{ config(materialized='view') }}
-- FEED for the merged SAT_LNK_CLAIM_PARTY_ROLE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the roles and lose the multi-active key
-- (one claim-party can hold several PARTY_ROLE_TYPE + ROLE_SEQUENCE rows). Replaces the old
-- satfeed_mt_sat_lnk_claim_party_role (3 feeders) and the Opus Partner single source.
--   * Opus Partner: stg2_op__claim_party_role                                   -> SOURCE_SYSTEM 'OPUS'
--   * Maximus Travel: stg2_mt__claim_party_role_{reserve, clmpty, clmrsk_party} -> SOURCE_SYSTEM 'MAXIMUS'
--   * SOURCE_SYSTEM ('OPUS' / 'MAXIMUS') is the merged sat's record source column (src_source); there is
--     no RECORD_SOURCE column. It is not in the HASHDIFF.
--   * CLAIM_PARTY_SYSTEM_HKEY = hash(CLAIM_PARTY_HKEY, SOURCE_SYSTEM) is the merged sat's key, so each system's
--     role set is versioned on its own. CLAIM_PARTY_HKEY is carried as a plain column for joins to LNK_CLAIM_PARTY.
--   * Exact duplicates (same key, system, role type, role sequence) are collapsed to the latest row, so two
--     feeders giving the same role do not count twice. Rows with a NULL key are dropped.
{%- set sources = [
    {'model': 'stg2_op__claim_party_role',               'system': 'OPUS'},
    {'model': 'stg2_mt__claim_party_role_reserve',       'system': 'MAXIMUS'},
    {'model': 'stg2_mt__claim_party_role_clmpty',        'system': 'MAXIMUS'},
    {'model': 'stg2_mt__claim_party_role_clmrsk_party',  'system': 'MAXIMUS'}
] %}
with unioned as (
    {%- for s in sources %}
    select
        CLAIM_PARTY_HKEY,
        PARTY_ROLE_TYPE,
        ROLE_SEQUENCE,
        HASHDIFF,
        LOAD_DATETIME,
        '{{ s.system }}' as SOURCE_SYSTEM
    from {{ ref(s.model) }}
    where CLAIM_PARTY_HKEY is not null
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
)
select
    {{ automate_dv.hash(columns=['CLAIM_PARTY_HKEY', 'SOURCE_SYSTEM'], alias='CLAIM_PARTY_SYSTEM_HKEY') }},
    CLAIM_PARTY_HKEY,
    SOURCE_SYSTEM,
    PARTY_ROLE_TYPE,
    ROLE_SEQUENCE,
    HASHDIFF,
    LOAD_DATETIME,
    {{ dbt_run_ts() }} as DBT_RUN_TS
from unioned
qualify row_number() over (
    partition by CLAIM_PARTY_HKEY, SOURCE_SYSTEM, PARTY_ROLE_TYPE, ROLE_SEQUENCE
    order by LOAD_DATETIME desc
) = 1
