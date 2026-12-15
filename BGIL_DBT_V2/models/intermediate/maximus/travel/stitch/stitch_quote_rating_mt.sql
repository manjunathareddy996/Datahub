{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for QUOTE_RATING_MT (Maximus Travel), QUOTE grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__quote_rating, the single source_model of sat_quote_rating_mt.
{%- set sources = [
    {
        'model': 'stg_mt__uwr_qpd',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(policy_quote_number),'') is not null then nullif(trim(policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'total_discount_amount', 'tgt': 'discount_amount', 'cast': None},
            {'expr': 'total_loading_amount', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'premium_frequency', 'tgt': 'premium_frequency', 'cast': None},
            {'expr': 'commission', 'tgt': 'commission_amount', 'cast': None},
            {'expr': 'new_prem_indicator', 'tgt': 'new_premium_indicator', 'cast': None},
            {'expr': 'strprivilege_code', 'tgt': 'privilege_scheme_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'base_premium', 'tgt': 'base_premium', 'cast': None},
            {'expr': 'gross_premium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'loading', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'net_premium', 'tgt': 'net_premium', 'cast': None},
            {'expr': 'payment_frequency', 'tgt': 'premium_frequency', 'cast': None},
            {'expr': 'additional_premium', 'tgt': 'additional_premium_amount', 'cast': None},
            {'expr': 'admin_charges', 'tgt': 'administration_charges_amount', 'cast': None},
            {'expr': 'amount_recevied', 'tgt': 'amount_received', 'cast': None},
            {'expr': 'auto_adjusted_amount', 'tgt': 'auto_adjusted_premium_amount', 'cast': None},
            {'expr': 'auto_adjustment_limit_discount', 'tgt': 'auto_adjustment_discount_limit_amount', 'cast': None},
            {'expr': 'auto_adjustment_limit_loading', 'tgt': 'auto_adjustment_loading_limit_amount', 'cast': None},
            {'expr': 'bank_charges', 'tgt': 'bank_charges_amount', 'cast': None},
            {'expr': 'cess', 'tgt': 'cess_amount', 'cast': None},
            {'expr': 'cgst_amount', 'tgt': 'cgst_amount', 'cast': None},
            {'expr': 'date_for_commission_change', 'tgt': 'commission_change_effective_date', 'cast': 'timestamp_ntz'},
            {'expr': 'cover_level_transaction_currency_for_sum_insured', 'tgt': 'cover_level_sum_insured_transaction_currency_code', 'cast': None},
            {'expr': 'calculated_amount_for_elapsed_period', 'tgt': 'elapsed_period_premium_amount', 'cast': None},
            {'expr': 'gst_bifurcation', 'tgt': 'gst_bifurcation', 'cast': None},
            {'expr': 'gst_tds', 'tgt': 'gst_tds_amount', 'cast': None},
            {'expr': 'gst_type', 'tgt': 'gst_type', 'cast': None},
            {'expr': 'igst_amount', 'tgt': 'igst_amount', 'cast': None},
            {'expr': 'refund_amount_manual', 'tgt': 'manual_refund_amount', 'cast': None},
            {'expr': 'net_premium_in_premium_currency', 'tgt': 'net_premium_in_premium_currency', 'cast': None},
            {'expr': 'policy_level_transaction_currency_for_sum_insured', 'tgt': 'policy_level_sum_insured_transaction_currency_code', 'cast': None},
            {'expr': 'policy_premium_in_base_currency', 'tgt': 'policy_premium_in_base_currency', 'cast': None},
            {'expr': 'policy_premium_in_transaction_currency', 'tgt': 'policy_premium_in_transaction_currency', 'cast': None},
            {'expr': 'policy_premium_value', 'tgt': 'policy_premium_value', 'cast': None},
            {'expr': 'loaded_premium', 'tgt': 'premium_after_loading_amount', 'cast': None},
            {'expr': 'policy_premium_without_loading', 'tgt': 'premium_before_loading_amount', 'cast': None},
            {'expr': 'calculator_urn_number', 'tgt': 'premium_calculator_urn', 'cast': None},
            {'expr': 'premium_currency', 'tgt': 'premium_currency_code', 'cast': None},
            {'expr': 'premium_currency_exchange_rate', 'tgt': 'premium_currency_exchange_rate', 'cast': None},
            {'expr': 'opus_float_type', 'tgt': 'premium_float_account_type', 'cast': None},
            {'expr': 'refund_amount', 'tgt': 'refund_amount', 'cast': None},
            {'expr': 'retained_admin_charges', 'tgt': 'retained_admin_charges_amount', 'cast': None},
            {'expr': 'service_charge', 'tgt': 'service_charge_amount', 'cast': None},
            {'expr': 'sgst_amount', 'tgt': 'sgst_amount', 'cast': None},
            {'expr': 'stamp_receipt_no', 'tgt': 'stamp_duty_receipt_number', 'cast': None},
            {'expr': 'total_fees', 'tgt': 'total_fees_amount', 'cast': None},
            {'expr': 'premium_collected', 'tgt': 'total_premium_collected', 'cast': None},
            {'expr': 'total_taxes', 'tgt': 'total_tax_amount', 'cast': None},
            {'expr': 'calculated_amount_for_remaining_period', 'tgt': 'unexpired_period_premium_amount', 'cast': None},
            {'expr': 'utgst_amount', 'tgt': 'utgst_amount', 'cast': None},
            {'expr': 'writeoff_waiver_flag', 'tgt': 'write_off_waiver_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'premium', 'tgt': 'base_premium', 'cast': None},
            {'expr': 'premium_adjustment', 'tgt': 'premium_adjustment_amount', 'cast': None},
            {'expr': 'premium_adjustment_type', 'tgt': 'premium_adjustment_type', 'cast': None},
            {'expr': 'premium_in_bhd', 'tgt': 'premium_amount_in_bhd', 'cast': None},
            {'expr': 'premium_collected', 'tgt': 'premium_collected_amount', 'cast': None},
            {'expr': 'risk_load_type', 'tgt': 'risk_loading_type', 'cast': None},
            {'expr': 'risk_premium_in_base_currency', 'tgt': 'risk_premium_in_base_currency', 'cast': None},
            {'expr': 'risk_premium_in_transaction_currency', 'tgt': 'risk_premium_in_transaction_currency', 'cast': None},
            {'expr': 'total_fees', 'tgt': 'total_fees_amount', 'cast': None},
            {'expr': 'total_premium_due', 'tgt': 'total_premium_due', 'cast': None},
            {'expr': 'total_taxes', 'tgt': 'total_tax_amount', 'cast': None},
            {'expr': 'travelling_companion_discount', 'tgt': 'travelling_companion_discount_amount', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['base_premium', 'discount_amount', 'gross_premium', 'loading_amount', 'net_premium', 'premium_frequency', 'additional_premium_amount', 'administration_charges_amount', 'amount_received', 'auto_adjusted_premium_amount', 'auto_adjustment_discount_limit_amount', 'auto_adjustment_loading_limit_amount', 'bank_charges_amount', 'cess_amount', 'cgst_amount', 'commission_amount', 'commission_change_effective_date', 'cover_level_sum_insured_transaction_currency_code', 'elapsed_period_premium_amount', 'gst_bifurcation', 'gst_tds_amount', 'gst_type', 'igst_amount', 'manual_refund_amount', 'net_premium_in_premium_currency', 'new_premium_indicator', 'policy_level_sum_insured_transaction_currency_code', 'policy_premium_in_base_currency', 'policy_premium_in_transaction_currency', 'policy_premium_value', 'premium_adjustment_amount', 'premium_adjustment_type', 'premium_after_loading_amount', 'premium_amount_in_bhd', 'premium_before_loading_amount', 'premium_calculator_urn', 'premium_collected_amount', 'premium_currency_code', 'premium_currency_exchange_rate', 'premium_float_account_type', 'privilege_scheme_code', 'refund_amount', 'retained_admin_charges_amount', 'risk_loading_type', 'risk_premium_in_base_currency', 'risk_premium_in_transaction_currency', 'service_charge_amount', 'sgst_amount', 'stamp_duty_receipt_number', 'total_fees_amount', 'total_premium_collected', 'total_premium_due', 'total_tax_amount', 'travelling_companion_discount_amount', 'unexpired_period_premium_amount', 'utgst_amount', 'write_off_waiver_indicator'] -%}
{%- set coalesce_rules = {
    'base_premium': ['t1', 't2'],
    'discount_amount': ['t0'],
    'gross_premium': ['t1'],
    'loading_amount': ['t0', 't1'],
    'net_premium': ['t1'],
    'premium_frequency': ['t0', 't1'],
    'additional_premium_amount': ['t1'],
    'administration_charges_amount': ['t1'],
    'amount_received': ['t1'],
    'auto_adjusted_premium_amount': ['t1'],
    'auto_adjustment_discount_limit_amount': ['t1'],
    'auto_adjustment_loading_limit_amount': ['t1'],
    'bank_charges_amount': ['t1'],
    'cess_amount': ['t1'],
    'cgst_amount': ['t1'],
    'commission_amount': ['t0'],
    'commission_change_effective_date': ['t1'],
    'cover_level_sum_insured_transaction_currency_code': ['t1'],
    'elapsed_period_premium_amount': ['t1'],
    'gst_bifurcation': ['t1'],
    'gst_tds_amount': ['t1'],
    'gst_type': ['t1'],
    'igst_amount': ['t1'],
    'manual_refund_amount': ['t1'],
    'net_premium_in_premium_currency': ['t1'],
    'new_premium_indicator': ['t0'],
    'policy_level_sum_insured_transaction_currency_code': ['t1'],
    'policy_premium_in_base_currency': ['t1'],
    'policy_premium_in_transaction_currency': ['t1'],
    'policy_premium_value': ['t1'],
    'premium_adjustment_amount': ['t2'],
    'premium_adjustment_type': ['t2'],
    'premium_after_loading_amount': ['t1'],
    'premium_amount_in_bhd': ['t2'],
    'premium_before_loading_amount': ['t1'],
    'premium_calculator_urn': ['t1'],
    'premium_collected_amount': ['t2'],
    'premium_currency_code': ['t1'],
    'premium_currency_exchange_rate': ['t1'],
    'premium_float_account_type': ['t1'],
    'privilege_scheme_code': ['t0'],
    'refund_amount': ['t1'],
    'retained_admin_charges_amount': ['t1'],
    'risk_loading_type': ['t2'],
    'risk_premium_in_base_currency': ['t2'],
    'risk_premium_in_transaction_currency': ['t2'],
    'service_charge_amount': ['t1'],
    'sgst_amount': ['t1'],
    'stamp_duty_receipt_number': ['t1'],
    'total_fees_amount': ['t1', 't2'],
    'total_premium_collected': ['t1'],
    'total_premium_due': ['t2'],
    'total_tax_amount': ['t1', 't2'],
    'travelling_companion_discount_amount': ['t2'],
    'unexpired_period_premium_amount': ['t1'],
    'utgst_amount': ['t1'],
    'write_off_waiver_indicator': ['t1']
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
