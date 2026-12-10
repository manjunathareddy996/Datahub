{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for QUOTE_HEADER_MT (Maximus Travel), QUOTE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__quote_header, the single source_model of sat_quote_header_mt.
{%- set sources = [
    {
        'model': 'stg_mt__uwr_qpd',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(policy_quote_number),'') is not null then nullif(trim(policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'application_code', 'tgt': 'quote_source', 'cast': None},
            {'expr': 'policy_status_code', 'tgt': 'quote_status', 'cast': None},
            {'expr': 'policy_inception_date', 'tgt': 'requested_cover_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_term', 'tgt': 'requested_policy_term', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'crm_reference_number', 'tgt': 'lead_reference', 'cast': None},
            {'expr': 'policy_holder', 'tgt': 'prospect_reference', 'cast': None},
            {'expr': 'remarks', 'tgt': 'quote_remarks', 'cast': None},
            {'expr': 'issuance_source', 'tgt': 'quote_source', 'cast': None},
            {'expr': 'policy_inception_date', 'tgt': 'requested_cover_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_duration', 'tgt': 'requested_policy_term', 'cast': None},
            {'expr': 'sum_insured', 'tgt': 'requested_sum_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'data_source', 'tgt': 'quote_source', 'cast': None},
            {'expr': 'policy_inception_date', 'tgt': 'requested_cover_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_duration', 'tgt': 'requested_policy_term', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['lead_reference', 'prospect_reference', 'quote_remarks', 'quote_source', 'quote_status', 'requested_cover_start_date', 'requested_policy_term', 'requested_sum_insured'] -%}
{%- set coalesce_rules = {
    'lead_reference': ['t1'],
    'prospect_reference': ['t1'],
    'quote_remarks': ['t1'],
    'quote_source': ['t0', 't1', 't2'],
    'quote_status': ['t0'],
    'requested_cover_start_date': ['t0', 't1', 't2'],
    'requested_policy_term': ['t0', 't1', 't2'],
    'requested_sum_insured': ['t1']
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
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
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
