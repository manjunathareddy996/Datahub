{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for LNK_ROLE_NOMINEE_BENEFICIARY_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__lnk_role_nominee_beneficiary, the single source_model of sat_lnk_role_nominee_beneficiary_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'appointee_name', 'tgt': 'appointee_name', 'cast': None},
            {'expr': 'allocation_percentage', 'tgt': 'nomination_percentage', 'cast': None},
            {'expr': 'relation_with_insured', 'tgt': 'relationship_to_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(nominee_name),'') is not null then 'NOMINEE:' || md5(upper(trim(nullif(trim(nominee_name), '')))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'appointee_name', 'tgt': 'appointee_name', 'cast': None},
            {'expr': 'allocation_percentage', 'tgt': 'nomination_percentage', 'cast': None},
            {'expr': 'relation_with_insured', 'tgt': 'relationship_to_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['appointee_name', 'nomination_percentage', 'relationship_to_insured'] -%}
{%- set coalesce_rules = {
    'appointee_name': ['t0', 't1'],
    'nomination_percentage': ['t0', 't1'],
    'relationship_to_insured': ['t0', 't1']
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
