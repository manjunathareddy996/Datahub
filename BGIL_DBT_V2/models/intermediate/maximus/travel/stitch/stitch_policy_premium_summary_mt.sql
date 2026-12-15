{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_PREMIUM_SUMMARY_MT (Maximus Travel), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__policy_premium_summary, the single source_model of sat_policy_premium_summary_mt.
{%- set sources = [
    {
        'model': 'stg_mt__uwr_pol',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'total_premium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'net_premium', 'tgt': 'net_premium', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'total_premium_due', 'tgt': 'premium_outstanding', 'cast': None},
            {'expr': 'premium_collected', 'tgt': 'total_premium_collected', 'cast': None},
            {'expr': 'rate_percentage', 'tgt': 'premium_rate_percentage', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'base_premium', 'tgt': 'base_premium', 'cast': None},
            {'expr': 'gross_premium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'loading', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'net_premium', 'tgt': 'net_premium', 'cast': None},
            {'expr': 'refund_amount', 'tgt': 'refund_amount', 'cast': None},
            {'expr': 'premium_collected', 'tgt': 'total_premium_collected', 'cast': None},
            {'expr': 'additional_premium', 'tgt': 'additional_premium_amount', 'cast': None},
            {'expr': 'admin_charges', 'tgt': 'administration_charges_amount', 'cast': None},
            {'expr': 'auto_adjusted_amount', 'tgt': 'auto_adjusted_premium_amount', 'cast': None},
            {'expr': 'auto_adjustment_limit_discount', 'tgt': 'auto_adjustment_discount_limit_amount', 'cast': None},
            {'expr': 'auto_adjustment_limit_loading', 'tgt': 'auto_adjustment_loading_limit_amount', 'cast': None},
            {'expr': 'bank_charges', 'tgt': 'bank_charges_amount', 'cast': None},
            {'expr': 'refund_amount_manual', 'tgt': 'manual_refund_amount', 'cast': None},
            {'expr': 'net_premium_in_premium_currency', 'tgt': 'net_premium_in_premium_currency', 'cast': None},
            {'expr': 'policy_premium_in_base_currency', 'tgt': 'policy_premium_in_base_currency', 'cast': None},
            {'expr': 'policy_premium_in_transaction_currency', 'tgt': 'policy_premium_in_transaction_currency', 'cast': None},
            {'expr': 'policy_premium_value', 'tgt': 'policy_premium_value', 'cast': None},
            {'expr': 'loaded_premium', 'tgt': 'premium_after_loading_amount', 'cast': None},
            {'expr': 'policy_premium_without_loading', 'tgt': 'premium_before_loading_amount', 'cast': None},
            {'expr': 'calculator_urn_number', 'tgt': 'premium_calculator_urn', 'cast': None},
            {'expr': 'premium_currency', 'tgt': 'premium_currency_code', 'cast': None},
            {'expr': 'premium_currency_exchange_rate', 'tgt': 'premium_currency_exchange_rate', 'cast': None},
            {'expr': 'opus_float_type', 'tgt': 'premium_float_account_type', 'cast': None},
            {'expr': 'service_charge', 'tgt': 'service_charge_amount', 'cast': None},
            {'expr': 'total_fees', 'tgt': 'total_fees_amount', 'cast': None},
            {'expr': 'writeoff_waiver_flag', 'tgt': 'write_off_waiver_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol_prevpol',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'total_premium', 'tgt': 'gross_premium', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PREVIOUS_POLICY_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_prem',
        'alias': 't4',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'outstanding_premium', 'tgt': 'premium_outstanding', 'cast': None},
            {'expr': 'collected_premium', 'tgt': 'total_premium_collected', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_PREMIUM_DETAILS'
    }
] -%}
{%- set output_columns = ['base_premium', 'gross_premium', 'loading_amount', 'net_premium', 'premium_outstanding', 'refund_amount', 'total_premium_collected', 'additional_premium_amount', 'administration_charges_amount', 'auto_adjusted_premium_amount', 'auto_adjustment_discount_limit_amount', 'auto_adjustment_loading_limit_amount', 'bank_charges_amount', 'manual_refund_amount', 'net_premium_in_premium_currency', 'policy_premium_in_base_currency', 'policy_premium_in_transaction_currency', 'policy_premium_value', 'premium_after_loading_amount', 'premium_before_loading_amount', 'premium_calculator_urn', 'premium_currency_code', 'premium_currency_exchange_rate', 'premium_float_account_type', 'premium_rate_percentage', 'service_charge_amount', 'total_fees_amount', 'write_off_waiver_indicator'] -%}
{%- set coalesce_rules = {
    'base_premium': ['t2'],
    'gross_premium': ['t0', 't2', 't3'],
    'loading_amount': ['t2'],
    'net_premium': ['t0', 't2'],
    'premium_outstanding': ['t1', 't4'],
    'refund_amount': ['t2'],
    'total_premium_collected': ['t1', 't2', 't4'],
    'additional_premium_amount': ['t2'],
    'administration_charges_amount': ['t2'],
    'auto_adjusted_premium_amount': ['t2'],
    'auto_adjustment_discount_limit_amount': ['t2'],
    'auto_adjustment_loading_limit_amount': ['t2'],
    'bank_charges_amount': ['t2'],
    'manual_refund_amount': ['t2'],
    'net_premium_in_premium_currency': ['t2'],
    'policy_premium_in_base_currency': ['t2'],
    'policy_premium_in_transaction_currency': ['t2'],
    'policy_premium_value': ['t2'],
    'premium_after_loading_amount': ['t2'],
    'premium_before_loading_amount': ['t2'],
    'premium_calculator_urn': ['t2'],
    'premium_currency_code': ['t2'],
    'premium_currency_exchange_rate': ['t2'],
    'premium_float_account_type': ['t2'],
    'premium_rate_percentage': ['t1'],
    'service_charge_amount': ['t2'],
    'total_fees_amount': ['t2'],
    'write_off_waiver_indicator': ['t2']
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
