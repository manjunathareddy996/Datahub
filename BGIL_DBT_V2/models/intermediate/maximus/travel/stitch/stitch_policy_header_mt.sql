{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_HEADER_MT (Maximus Travel), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__policy_header, the single source_model of sat_policy_header_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w1_policyno),'') is not null then nullif(trim(w1_policyno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'policy_status', 'tgt': 'policy_status', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_date', 'tgt': 'risk_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'channel_name', 'tgt': 'distribution_channel_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w1_policyno),'') is not null then nullif(trim(w1_policyno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'total_si_policy_currency', 'tgt': 'currency_code', 'cast': None},
            {'expr': 'total_si_amount_in_policy_si_currency', 'tgt': 'sum_insured_total', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'policy_status', 'tgt': 'policy_status', 'cast': None},
            {'expr': 'policy_duration', 'tgt': 'policy_term', 'cast': None},
            {'expr': 'payment_frequency', 'tgt': 'premium_frequency', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_date', 'tgt': 'risk_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_intimation_date', 'tgt': 'policy_intimation_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_durationunit', 'tgt': 'policy_term_unit', 'cast': None},
            {'expr': 'premium_mode', 'tgt': 'premium_payment_mode', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'source_of_business', 'tgt': 'policy_channel_type', 'cast': None},
            {'expr': 'policy_reference_number', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'policy_duration', 'tgt': 'policy_term', 'cast': None},
            {'expr': 'coalesce(policy_type, typeofpolicy)', 'tgt': 'policy_type', 'cast': None},
            {'expr': 'policy_expiry_time', 'tgt': 'risk_end_time', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_date', 'tgt': 'risk_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_time', 'tgt': 'risk_start_time', 'cast': None},
            {'expr': 'premium_options', 'tgt': 'premium_payment_option', 'cast': None},
            {'expr': 'reins_pending_indicator', 'tgt': 'reinsurance_placement_pending_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't4',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coinsurance_applicable', 'tgt': 'co_insurance_indicator', 'cast': None},
            {'expr': 'first_time_executed', 'tgt': 'first_year_indicator', 'cast': None},
            {'expr': 'policy_holder', 'tgt': 'policyholder_reference', 'cast': None},
            {'expr': 'bagic_contract_id', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'remarks', 'tgt': 'policy_remarks', 'cast': None},
            {'expr': 'policy_sub_status', 'tgt': 'policy_sub_status', 'cast': None},
            {'expr': 'policy_duration', 'tgt': 'policy_term', 'cast': None},
            {'expr': 'coalesce(master_policy_type, policy_type)', 'tgt': 'policy_type', 'cast': None},
            {'expr': 'payment_frequency', 'tgt': 'premium_frequency', 'cast': None},
            {'expr': 'bill_to', 'tgt': 'premium_payer_reference', 'cast': None},
            {'expr': 'policy_expiry_time', 'tgt': 'risk_end_time', 'cast': None},
            {'expr': 'coalesce(expiring_policy_expiry_date, policy_expiry_date)', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_date', 'tgt': 'risk_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_time', 'tgt': 'risk_start_time', 'cast': None},
            {'expr': 'sum_insured', 'tgt': 'sum_insured_total', 'cast': None},
            {'expr': 'cbm_reference_id', 'tgt': 'cbm_reference_number', 'cast': None},
            {'expr': 'cover_level_transaction_currency_for_sum_insured', 'tgt': 'cover_level_sum_insured_transaction_currency_code', 'cast': None},
            {'expr': 'crm_reference_number', 'tgt': 'crm_reference_number', 'cast': None},
            {'expr': 'reference_details', 'tgt': 'external_reference_details', 'cast': None},
            {'expr': 'reference_id', 'tgt': 'external_reference_identifier', 'cast': None},
            {'expr': 'unit', 'tgt': 'operating_unit_code', 'cast': None},
            {'expr': 'policy_level_transaction_currency_for_sum_insured', 'tgt': 'policy_level_sum_insured_transaction_currency_code', 'cast': None},
            {'expr': 'unique_identification_code_for_policy', 'tgt': 'policy_unique_identification_code', 'cast': None},
            {'expr': 'reference_no', 'tgt': 'premium_transaction_reference_number', 'cast': None},
            {'expr': 'policy_id', 'tgt': 'source_policy_identifier', 'cast': None},
            {'expr': 'policy_rid', 'tgt': 'source_record_identifier', 'cast': None},
            {'expr': 'sum_insured_currency', 'tgt': 'sum_insured_currency_code', 'cast': None},
            {'expr': 'sum_insured_currency_exchange_rate', 'tgt': 'sum_insured_currency_exchange_rate', 'cast': None},
            {'expr': 'policy_sum_insured_in_base_currency', 'tgt': 'sum_insured_total_in_base_currency', 'cast': None},
            {'expr': 'sum_insured_in_si_currency', 'tgt': 'sum_insured_total_in_sum_insured_currency', 'cast': None},
            {'expr': 'policy_sum_insured_in_transaction_currency', 'tgt': 'sum_insured_total_in_transaction_currency', 'cast': None},
            {'expr': 'underwriting_rqrd_flag', 'tgt': 'underwriting_referral_required_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol_prevpol',
        'alias': 't5',
        'key_expr': "nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'product_code', 'tgt': 'product_reference', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'policy_inception_date', 'tgt': 'risk_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'sum_insured', 'tgt': 'sum_insured_total', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PREVIOUS_POLICY_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't6',
        'key_expr': "nullif(trim(case when nullif(trim(expiring_policy_number),'') is not null then nullif(trim(expiring_policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'master_policy_type', 'tgt': 'policy_type', 'cast': None},
            {'expr': 'expiring_policy_expiry_date', 'tgt': 'risk_expiry_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['co_insurance_indicator', 'currency_code', 'first_year_indicator', 'policyholder_reference', 'policy_channel_type', 'policy_reference_number', 'policy_remarks', 'policy_status', 'policy_sub_status', 'policy_term', 'policy_type', 'premium_frequency', 'premium_payer_reference', 'product_reference', 'risk_end_time', 'risk_expiry_date', 'risk_inception_date', 'risk_start_time', 'sum_insured_total', 'cbm_reference_number', 'cover_level_sum_insured_transaction_currency_code', 'crm_reference_number', 'distribution_channel_name', 'external_reference_details', 'external_reference_identifier', 'operating_unit_code', 'policy_intimation_date', 'policy_level_sum_insured_transaction_currency_code', 'policy_term_unit', 'policy_unique_identification_code', 'premium_payment_mode', 'premium_payment_option', 'premium_transaction_reference_number', 'reinsurance_placement_pending_indicator', 'source_policy_identifier', 'source_record_identifier', 'sum_insured_currency_code', 'sum_insured_currency_exchange_rate', 'sum_insured_total_in_base_currency', 'sum_insured_total_in_sum_insured_currency', 'sum_insured_total_in_transaction_currency', 'underwriting_referral_required_indicator'] -%}
{%- set coalesce_rules = {
    'co_insurance_indicator': ['t4'],
    'currency_code': ['t1'],
    'first_year_indicator': ['t4'],
    'policyholder_reference': ['t4'],
    'policy_channel_type': ['t3'],
    'policy_reference_number': ['t3', 't4'],
    'policy_remarks': ['t4'],
    'policy_status': ['t0', 't2'],
    'policy_sub_status': ['t4'],
    'policy_term': ['t2', 't3', 't4'],
    'policy_type': ['t3', 't4', 't6'],
    'premium_frequency': ['t2', 't4'],
    'premium_payer_reference': ['t4'],
    'product_reference': ['t5'],
    'risk_end_time': ['t3', 't4'],
    'risk_expiry_date': ['t0', 't2', 't3', 't4', 't5', 't6'],
    'risk_inception_date': ['t0', 't2', 't3', 't4', 't5'],
    'risk_start_time': ['t3', 't4'],
    'sum_insured_total': ['t1', 't4', 't5'],
    'cbm_reference_number': ['t4'],
    'cover_level_sum_insured_transaction_currency_code': ['t4'],
    'crm_reference_number': ['t4'],
    'distribution_channel_name': ['t0'],
    'external_reference_details': ['t4'],
    'external_reference_identifier': ['t4'],
    'operating_unit_code': ['t4'],
    'policy_intimation_date': ['t2'],
    'policy_level_sum_insured_transaction_currency_code': ['t4'],
    'policy_term_unit': ['t2'],
    'policy_unique_identification_code': ['t4'],
    'premium_payment_mode': ['t2'],
    'premium_payment_option': ['t3'],
    'premium_transaction_reference_number': ['t4'],
    'reinsurance_placement_pending_indicator': ['t3'],
    'source_policy_identifier': ['t4'],
    'source_record_identifier': ['t4'],
    'sum_insured_currency_code': ['t4'],
    'sum_insured_currency_exchange_rate': ['t4'],
    'sum_insured_total_in_base_currency': ['t4'],
    'sum_insured_total_in_sum_insured_currency': ['t4'],
    'sum_insured_total_in_transaction_currency': ['t4'],
    'underwriting_referral_required_indicator': ['t4']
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
