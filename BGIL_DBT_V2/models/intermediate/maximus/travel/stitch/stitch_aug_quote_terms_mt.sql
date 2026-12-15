{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_QUOTE_TERMS_MT (Maximus Travel), QUOTE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__aug_quote_terms, the single source_model of sat_aug_quote_terms_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'cancellation_basis', 'tgt': 'cancellation_premium_basis', 'cast': None},
            {'expr': 'child_policy_plan', 'tgt': 'child_policy_plan_code', 'cast': None},
            {'expr': 'coinsurance_applicable', 'tgt': 'co_insurance_indicator', 'cast': None},
            {'expr': 'customized', 'tgt': 'customised_product_indicator', 'cast': None},
            {'expr': 'excluded_country_details', 'tgt': 'excluded_countries_description', 'cast': None},
            {'expr': 'excluded_countries_remarks', 'tgt': 'excluded_countries_remarks', 'cast': None},
            {'expr': 'excluded_event_details', 'tgt': 'excluded_events_description', 'cast': None},
            {'expr': 'excluded_events_remarks', 'tgt': 'excluded_events_remarks', 'cast': None},
            {'expr': 'mandatory_questionnaire', 'tgt': 'mandatory_questionnaire_indicator', 'cast': None},
            {'expr': 'bypass_rules', 'tgt': 'underwriting_rules_bypassed_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'policy_country', 'tgt': 'jurisdiction_country_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST'
    }
] -%}
{%- set output_columns = ['cancellation_premium_basis', 'child_policy_plan_code', 'co_insurance_indicator', 'customised_product_indicator', 'excluded_countries_description', 'excluded_countries_remarks', 'excluded_events_description', 'excluded_events_remarks', 'jurisdiction_country_code', 'mandatory_questionnaire_indicator', 'underwriting_rules_bypassed_indicator'] -%}
{%- set coalesce_rules = {
    'cancellation_premium_basis': ['t0'],
    'child_policy_plan_code': ['t0'],
    'co_insurance_indicator': ['t0'],
    'customised_product_indicator': ['t0'],
    'excluded_countries_description': ['t0'],
    'excluded_countries_remarks': ['t0'],
    'excluded_events_description': ['t0'],
    'excluded_events_remarks': ['t0'],
    'jurisdiction_country_code': ['t1'],
    'mandatory_questionnaire_indicator': ['t0'],
    'underwriting_rules_bypassed_indicator': ['t0']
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
