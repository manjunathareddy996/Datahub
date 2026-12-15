{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_PARTY_RELATIONSHIP_PROFILE_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__aug_party_relationship_profile, the single source_model of sat_aug_party_relationship_profile_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'related_party', 'tgt': 'related_party_reference', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'are_you_an_existing_bajaj_allianz_customer', 'tgt': 'existing_customer_declared_indicator', 'cast': None},
            {'expr': 'relationship_with_employee', 'tgt': 'relationship_with_employee', 'cast': None},
            {'expr': 'relationship_with_hni', 'tgt': 'relationship_with_hni_customer', 'cast': None},
            {'expr': 'relationship_with_prive', 'tgt': 'relationship_with_prive_customer', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'related_party', 'tgt': 'related_party_reference', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'are_you_an_existing_bajaj_allianz_customer', 'tgt': 'existing_customer_declared_indicator', 'cast': None},
            {'expr': 'relationship_with_employee', 'tgt': 'relationship_with_employee', 'cast': None},
            {'expr': 'relationship_with_hni', 'tgt': 'relationship_with_hni_customer', 'cast': None},
            {'expr': 'relationship_with_prive', 'tgt': 'relationship_with_prive_customer', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['existing_customer_declared_indicator', 'related_party_reference', 'relationship_with_employee', 'relationship_with_hni_customer', 'relationship_with_prive_customer'] -%}
{%- set coalesce_rules = {
    'existing_customer_declared_indicator': ['t1', 't3'],
    'related_party_reference': ['t0', 't2'],
    'relationship_with_employee': ['t1', 't3'],
    'relationship_with_hni_customer': ['t1', 't3'],
    'relationship_with_prive_customer': ['t1', 't3']
} %}
with
{%- for src in sources %}
{{ src.alias }}_raw as (
    select
        {{ src.key_expr }} as parent_bk,
        {%- for col in src.columns %}
        {%- if col.cast %}
        nullif(trim(to_varchar({{ col.expr }})), '')::{{ col.cast }} as {{ col.tgt }},
        {%- else %}
        nullif(trim(to_varchar({{ col.expr }})), '') as {{ col.tgt }},
        {%- endif %}
        {%- endfor %}
        {{ src.ldts_column }} as ldts
    from {{ ref(src.model) }}
),
{{ src.alias }} as (
    select * from {{ src.alias }}_raw
    where parent_bk is not null
    qualify row_number() over (partition by parent_bk order by ldts desc{% if src.columns %}, hash({% for col in src.columns %}{{ col.tgt }}{% if not loop.last %}, {% endif %}{% endfor %}) desc{% endif %}) = 1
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
