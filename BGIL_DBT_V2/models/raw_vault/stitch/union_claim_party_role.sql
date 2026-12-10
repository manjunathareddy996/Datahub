{{ config(materialized='view') }}
-- FEED for the merged SAT_LNK_CLAIM_PARTY_ROLE (multi-active). Plain SQL: no custom macro, no watermark.
-- This is a UNION, not a coalesce: a stitch would collapse the roles and lose the multi-active key
-- (one claim-party can hold several PARTY_ROLE_TYPE + ROLE_SEQUENCE rows). Replaces the old
-- satfeed_mt_sat_lnk_claim_party_role (3 feeders) and the Opus Partner single source.
--   * Opus Partner: stg2_op__claim_party_role                                   -> RECORD_SOURCE 'OPUS'
--   * Maximus Travel: stg2_mt__claim_party_role_{reserve, clmpty, clmrsk_party} -> RECORD_SOURCE 'MAXIMUS'
--   * Exact duplicates (same key, role type, role sequence) are collapsed to the latest row, so two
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
        '{{ s.system }}' as RECORD_SOURCE
    from {{ ref(s.model) }}
    where CLAIM_PARTY_HKEY is not null
    {%- if not loop.last %}
    union all
    {%- endif %}
    {%- endfor %}
)
select
    CLAIM_PARTY_HKEY,
    PARTY_ROLE_TYPE,
    ROLE_SEQUENCE,
    HASHDIFF,
    LOAD_DATETIME,
    RECORD_SOURCE
from unioned
qualify row_number() over (
    partition by CLAIM_PARTY_HKEY, PARTY_ROLE_TYPE, ROLE_SEQUENCE
    order by LOAD_DATETIME desc
) = 1
