{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_OBJECT_CORE_MT (Maximus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__risk_object_core, the single source_model of sat_risk_object_core_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w1_policyno),''), nullif(trim(risk_code),'')) is not null then 'RISK:' || coalesce(nullif(trim(w1_policyno), ''), '') || '#' || coalesce(nullif(trim(risk_code), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'risk_code', 'tgt': 'risk_class_code', 'cast': None},
            {'expr': 'risk_description', 'tgt': 'risk_object_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policyno),''), nullif(trim(riskcode),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policyno), ''), '') || '#' || coalesce(nullif(trim(riskcode), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'riskdesc', 'tgt': 'risk_object_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'risk_code', 'tgt': 'risk_class_code', 'cast': None},
            {'expr': 'risk_desc', 'tgt': 'risk_object_description', 'cast': None},
            {'expr': 'risk_serial_number', 'tgt': 'risk_line_sequence_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'number_of_mandays', 'tgt': 'exposure_quantity', 'cast': None},
            {'expr': 'unit', 'tgt': 'exposure_unit', 'cast': None},
            {'expr': 'coalesce(insuredinterest, insured_interest)', 'tgt': 'risk_object_description', 'cast': None},
            {'expr': 'risk_type', 'tgt': 'risk_object_type', 'cast': None},
            {'expr': 'entry_date', 'tgt': 'risk_entry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'forex_rate_at_risk_level', 'tgt': 'risk_level_exchange_rate', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl',
        'alias': 't4',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'risk_desc', 'tgt': 'risk_object_description', 'cast': None},
            {'expr': 'risk_serial_number', 'tgt': 'risk_object_reference_number', 'cast': None},
            {'expr': 'risk_code', 'tgt': 'risk_object_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't5',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'number_of_mandays', 'tgt': 'exposure_quantity', 'cast': None},
            {'expr': 'unit', 'tgt': 'exposure_unit', 'cast': None},
            {'expr': 'coalesce(insuredinterest, insured_interest)', 'tgt': 'risk_object_description', 'cast': None},
            {'expr': 'risk_type', 'tgt': 'risk_object_type', 'cast': None},
            {'expr': 'entry_date', 'tgt': 'risk_entry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'forex_rate_at_risk_level', 'tgt': 'risk_level_exchange_rate', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['exposure_quantity', 'exposure_unit', 'risk_class_code', 'risk_object_description', 'risk_object_reference_number', 'risk_object_type', 'risk_entry_date', 'risk_level_exchange_rate', 'risk_line_sequence_number'] -%}
{%- set coalesce_rules = {
    'exposure_quantity': ['t3', 't5'],
    'exposure_unit': ['t3', 't5'],
    'risk_class_code': ['t0', 't2'],
    'risk_object_description': ['t0', 't1', 't2', 't3', 't4', 't5'],
    'risk_object_reference_number': ['t4'],
    'risk_object_type': ['t3', 't4', 't5'],
    'risk_entry_date': ['t3', 't5'],
    'risk_level_exchange_rate': ['t3', 't5'],
    'risk_line_sequence_number': ['t2']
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
