{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_INSURED_MT (Maximus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__risk_person_insured, the single source_model of sat_risk_person_insured_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(insured_name, insured_person_name)', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member_type', 'tgt': 'member_type', 'cast': None},
            {'expr': 'ped_details', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'ped', 'tgt': 'pre_existing_disease_indicator', 'cast': None},
            {'expr': 'do_you_smoke_or_consume_tobacco', 'tgt': 'smoker_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || nullif(trim(w0_policy_quote_number), '') || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(insured_name, insured_person_name)', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member_type', 'tgt': 'member_type', 'cast': None},
            {'expr': 'ped_details', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'ped', 'tgt': 'pre_existing_disease_indicator', 'cast': None},
            {'expr': 'do_you_smoke_or_consume_tobacco', 'tgt': 'smoker_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['insured_member_name', 'member_type', 'pre_existing_disease_description', 'pre_existing_disease_indicator', 'smoker_indicator'] -%}
{%- set coalesce_rules = {
    'insured_member_name': ['t0', 't1'],
    'member_type': ['t0', 't1'],
    'pre_existing_disease_description': ['t0', 't1'],
    'pre_existing_disease_indicator': ['t0', 't1'],
    'smoker_indicator': ['t0', 't1']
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
