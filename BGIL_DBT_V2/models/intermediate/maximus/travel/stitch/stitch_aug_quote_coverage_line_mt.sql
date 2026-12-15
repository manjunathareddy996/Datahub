{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_QUOTE_COVERAGE_LINE_MT (Maximus Travel), QUOTE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__aug_quote_coverage_line, the single source_model of sat_aug_quote_coverage_line_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskc',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'cover_expiry_date', 'tgt': 'coverage_end_date', 'cast': 'timestamp_ntz'},
            {'expr': 'cover_inception_date', 'tgt': 'coverage_start_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'deductibleace', 'tgt': 'ace_variant_deductible_amount', 'cast': None},
            {'expr': 'ambulance_subcover', 'tgt': 'ambulance_sub_cover_value', 'cast': None},
            {'expr': 'common_carrier_type', 'tgt': 'common_carrier_type', 'cast': None},
            {'expr': 'cover_level_base_currency', 'tgt': 'coverage_base_currency_code', 'cast': None},
            {'expr': 'cover_expiry_date', 'tgt': 'coverage_end_date', 'cast': 'timestamp_ntz'},
            {'expr': 'forex_rate_at_cover_level', 'tgt': 'coverage_level_exchange_rate', 'cast': None},
            {'expr': 'cover_description_manual', 'tgt': 'coverage_manual_description', 'cast': None},
            {'expr': 'cover_premium_in_base_currency', 'tgt': 'coverage_premium_in_base_currency', 'cast': None},
            {'expr': 'cover_premium_in_transaction_currency', 'tgt': 'coverage_premium_in_transaction_currency', 'cast': None},
            {'expr': 'cover_inception_date', 'tgt': 'coverage_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'cover_level_transaction_currency_for_sum_insured', 'tgt': 'coverage_sum_insured_currency_code', 'cast': None},
            {'expr': 'cover_sum_insured_in_base_currency', 'tgt': 'coverage_sum_insured_in_base_currency', 'cast': None},
            {'expr': 'cover_sum_insured_in_transaction_currency', 'tgt': 'coverage_sum_insured_in_transaction_currency', 'cast': None},
            {'expr': 'cover_level_transaction_currency', 'tgt': 'coverage_transaction_currency_code', 'cast': None},
            {'expr': 'copayace', 'tgt': 'co_payment_percentage', 'cast': None},
            {'expr': 'deductible_value', 'tgt': 'deductible_amount', 'cast': None},
            {'expr': 'deductible_value_for_india', 'tgt': 'deductible_amount_for_india_losses', 'cast': None},
            {'expr': 'deductible_value_for_abroad', 'tgt': 'deductible_amount_for_overseas_losses', 'cast': None},
            {'expr': 'basis_of_deductible', 'tgt': 'deductible_application_basis', 'cast': None},
            {'expr': 'deductible_basis', 'tgt': 'deductible_computation_basis', 'cast': None},
            {'expr': 'deductible', 'tgt': 'deductible_descriptor', 'cast': None},
            {'expr': 'cover_level_fac_ri', 'tgt': 'facultative_reinsurance_indicator', 'cast': None},
            {'expr': 'cover_level_fac_ri_percentage', 'tgt': 'facultative_reinsurance_percentage', 'cast': None},
            {'expr': 'maximum_perioddays', 'tgt': 'maximum_cover_period_days', 'cast': None},
            {'expr': 'maximum_sum_insured', 'tgt': 'maximum_sum_insured', 'cast': None},
            {'expr': 'number_of_days', 'tgt': 'number_of_days_covered', 'cast': None},
            {'expr': 'number_of_weeks', 'tgt': 'number_of_weeks_covered', 'cast': None},
            {'expr': 'inconvenience_subcover', 'tgt': 'travel_inconvenience_sub_cover_value', 'cast': None},
            {'expr': 'cancellation_subcover', 'tgt': 'trip_cancellation_sub_cover_value', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'cover_level_base_currency', 'tgt': 'coverage_base_currency_code', 'cast': None},
            {'expr': 'cover_expiry_date', 'tgt': 'coverage_end_date', 'cast': 'timestamp_ntz'},
            {'expr': 'limit', 'tgt': 'coverage_limit_amount', 'cast': None},
            {'expr': 'cover_premium_in_base_currency', 'tgt': 'coverage_premium_in_base_currency', 'cast': None},
            {'expr': 'cover_premium_in_transaction_currency', 'tgt': 'coverage_premium_in_transaction_currency', 'cast': None},
            {'expr': 'cover_inception_date', 'tgt': 'coverage_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'cover_level_transaction_currency_for_sum_insured', 'tgt': 'coverage_sum_insured_currency_code', 'cast': None},
            {'expr': 'cover_sum_insured_in_base_currency', 'tgt': 'coverage_sum_insured_in_base_currency', 'cast': None},
            {'expr': 'cover_sum_insured_in_transaction_currency', 'tgt': 'coverage_sum_insured_in_transaction_currency', 'cast': None},
            {'expr': 'cover_level_transaction_currency', 'tgt': 'coverage_transaction_currency_code', 'cast': None},
            {'expr': 'endorsement_premium', 'tgt': 'endorsement_premium', 'cast': None},
            {'expr': 'gross_premium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'net_premium_in_premium_currency', 'tgt': 'net_premium_in_premium_currency', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['ace_variant_deductible_amount', 'ambulance_sub_cover_value', 'common_carrier_type', 'coverage_base_currency_code', 'coverage_end_date', 'coverage_level_exchange_rate', 'coverage_limit_amount', 'coverage_manual_description', 'coverage_premium_in_base_currency', 'coverage_premium_in_transaction_currency', 'coverage_start_date', 'coverage_sum_insured_currency_code', 'coverage_sum_insured_in_base_currency', 'coverage_sum_insured_in_transaction_currency', 'coverage_transaction_currency_code', 'co_payment_percentage', 'deductible_amount', 'deductible_amount_for_india_losses', 'deductible_amount_for_overseas_losses', 'deductible_application_basis', 'deductible_computation_basis', 'deductible_descriptor', 'endorsement_premium', 'facultative_reinsurance_indicator', 'facultative_reinsurance_percentage', 'gross_premium', 'maximum_cover_period_days', 'maximum_sum_insured', 'net_premium_in_premium_currency', 'number_of_days_covered', 'number_of_weeks_covered', 'travel_inconvenience_sub_cover_value', 'trip_cancellation_sub_cover_value'] -%}
{%- set coalesce_rules = {
    'ace_variant_deductible_amount': ['t1'],
    'ambulance_sub_cover_value': ['t1'],
    'common_carrier_type': ['t1'],
    'coverage_base_currency_code': ['t1', 't2'],
    'coverage_end_date': ['t0', 't1', 't2'],
    'coverage_level_exchange_rate': ['t1'],
    'coverage_limit_amount': ['t2'],
    'coverage_manual_description': ['t1'],
    'coverage_premium_in_base_currency': ['t1', 't2'],
    'coverage_premium_in_transaction_currency': ['t1', 't2'],
    'coverage_start_date': ['t0', 't1', 't2'],
    'coverage_sum_insured_currency_code': ['t1', 't2'],
    'coverage_sum_insured_in_base_currency': ['t1', 't2'],
    'coverage_sum_insured_in_transaction_currency': ['t1', 't2'],
    'coverage_transaction_currency_code': ['t1', 't2'],
    'co_payment_percentage': ['t1'],
    'deductible_amount': ['t1'],
    'deductible_amount_for_india_losses': ['t1'],
    'deductible_amount_for_overseas_losses': ['t1'],
    'deductible_application_basis': ['t1'],
    'deductible_computation_basis': ['t1'],
    'deductible_descriptor': ['t1'],
    'endorsement_premium': ['t2'],
    'facultative_reinsurance_indicator': ['t1'],
    'facultative_reinsurance_percentage': ['t1'],
    'gross_premium': ['t2'],
    'maximum_cover_period_days': ['t1'],
    'maximum_sum_insured': ['t1'],
    'net_premium_in_premium_currency': ['t2'],
    'number_of_days_covered': ['t1'],
    'number_of_weeks_covered': ['t1'],
    'travel_inconvenience_sub_cover_value': ['t1'],
    'trip_cancellation_sub_cover_value': ['t1']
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
