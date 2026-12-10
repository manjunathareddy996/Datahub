{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_EMPLOYMENT_MT (Maximus Travel), PARTY grain.
-- Same shape as the old stitch_incremental views in BGIL_DBT (sources / output_columns / coalesce_rules),
-- written as plain SQL here: no custom macro and no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source
--     every run, so a full refresh and an incremental run give the same result;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed
--     = top priority). A null in an earlier source falls to the next; if the top source later gets
--     a value, it takes over;
--   * record_source = source TABLE NAME(S) only (no system/LOB prefix) of the sources that have a row
--     for the key; load_datetime = max of
--     their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_employment (hash key + hashdiff), the single source_model of sat_party_employment_maxi_trv.
-- Column mapping from the old stg2_mt__uwr_pol_{ins_mbr,ins_mbr_pp_sp_pv,prp,prp_pp_sp_pv}; priority = old satfeed_mt
-- union order (member row, member pivot, proposer row, proposer pivot). The old build unioned these
-- rows into the sat; here they are coalesced into one row per party.
{%- set sources = [
    {
        'model': 'stg_mt__uwr_pol_ins_mbr',
        'alias': 't0',
        'key_column': 'party_code',
        'ldts_column': 'rec_refresh_at',
        'columns': [
            {'src': 'occupation', 'tgt': 'occupation_description'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_column': 'w0_party_code',
        'ldts_column': 'rec_refresh_at',
        'columns': [
            {'src': 'employer_name', 'tgt': 'employer_name'},
            {'src': 'occupation', 'tgt': 'occupation_description'},
            {'src': 'certification_no', 'tgt': 'professional_registration_number'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol_prp',
        'alias': 't2',
        'key_column': 'party_code',
        'ldts_column': 'rec_refresh_at',
        'columns': [
            {'src': 'occupation', 'tgt': 'occupation_description'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't3',
        'key_column': 'w0_party_code',
        'ldts_column': 'rec_refresh_at',
        'columns': [
            {'src': 'employer_name', 'tgt': 'employer_name'},
            {'src': 'occupation_list', 'tgt': 'occupation_code'},
            {'src': 'occupation', 'tgt': 'occupation_description'},
            {'src': 'certification_no', 'tgt': 'professional_registration_number'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['employer_name', 'occupation_code', 'occupation_description', 'professional_registration_number'] -%}
{%- set coalesce_rules = {
    'employer_name':                    ['t1', 't3'],
    'occupation_code':                  ['t3'],
    'occupation_description':           ['t0', 't1', 't2', 't3'],
    'professional_registration_number': ['t1', 't3']
} %}

with
{%- for src in sources %}
{{ src.alias }} as (
    select
        {{ src.key_column }} as parent_bk,
        {%- for col in src.columns %}
        nullif(trim(to_varchar({{ col.src }})), '') as {{ col.tgt }},
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
    where {{ src.key_column }} is not null
    qualify row_number() over (partition by {{ src.key_column }} order by {{ src.ldts_column }} desc) = 1
),
{%- endfor %}

all_keys as (
    {%- for src in sources %}
    select parent_bk from {{ src.alias }}
    {%- if not loop.last %}
    union
    {%- endif %}
    {%- endfor %}
)

select
    ak.parent_bk,
    {%- for col in output_columns %}
    {%- if coalesce_rules[col] | length == 1 %}
    {{ coalesce_rules[col][0] }}.{{ col }} as {{ col }},
    {%- else %}
    coalesce({% for a in coalesce_rules[col] %}{{ a }}.{{ col }}{% if not loop.last %}, {% endif %}{% endfor %}) as {{ col }},
    {%- endif %}
    {%- endfor %}
    array_to_string(array_construct_compact(
        {%- for src in sources %}
        case when {{ src.alias }}.parent_bk is not null then '{{ src.source_tag }}' end{% if not loop.last %},{% endif %}
        {%- endfor %}
    ), ', ') as record_source,
    greatest_ignore_nulls({% for src in sources %}{{ src.alias }}.ldts{% if not loop.last %}, {% endif %}{% endfor %}) as load_datetime
from all_keys ak
{%- for src in sources %}
left join {{ src.alias }} on {{ src.alias }}.parent_bk = ak.parent_bk
{%- endfor %}
