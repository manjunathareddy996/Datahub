{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CHANNEL_DEFINITION_MT (Maximus Travel), DISTRIBUTION_CHANNEL grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__channel_definition, the single source_model of sat_channel_definition_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(intermediary_code),'') is not null then 'IMD:' || nullif(trim(intermediary_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'intermediary_name', 'tgt': 'channel_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(imd_code),'') is not null then nullif(trim(imd_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'partner_name', 'tgt': 'channel_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(partner_ref),'') is not null then nullif(trim(partner_ref), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'partner_details', 'tgt': 'channel_remarks', 'cast': None},
            {'expr': 'partner_type', 'tgt': 'channel_type', 'cast': None},
            {'expr': 'sub_channel', 'tgt': 'sub_channel_code', 'cast': None},
            {'expr': 'sub_channel_effective_date', 'tgt': 'sub_channel_effective_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(imd_code),'') is not null then nullif(trim(imd_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'partner_name', 'tgt': 'channel_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['channel_name', 'channel_remarks', 'channel_type', 'sub_channel_code', 'sub_channel_effective_date'] -%}
{%- set coalesce_rules = {
    'channel_name': ['t0', 't1', 't3'],
    'channel_remarks': ['t2'],
    'channel_type': ['t2'],
    'sub_channel_code': ['t2'],
    'sub_channel_effective_date': ['t2']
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
