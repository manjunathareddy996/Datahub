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
            {'expr': 'policy_term', 'tgt': 'requested_policy_term', 'cast': None},
            {'expr': 'billing_stake', 'tgt': 'billing_stake_code', 'cast': None},
            {'expr': 'intimation_date', 'tgt': 'intimation_date', 'cast': None},
            {'expr': 'premium_mode', 'tgt': 'premium_payment_mode', 'cast': None},
            {'expr': 'refer_indicator', 'tgt': 'referral_indicator', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'requested_cover_end_date', 'cast': None},
            {'expr': 'policy_term_unit', 'tgt': 'requested_policy_term_unit', 'cast': None}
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
            {'expr': 'sum_insured', 'tgt': 'requested_sum_insured', 'cast': None},
            {'expr': 'reason', 'tgt': 'action_reason_text', 'cast': None},
            {'expr': 'type_of_business', 'tgt': 'business_type_code', 'cast': None},
            {'expr': 'cancelled_by', 'tgt': 'cancelled_by_user_reference', 'cast': None},
            {'expr': 'cbm_reference_id', 'tgt': 'cbm_reference_number', 'cast': None},
            {'expr': 'coalesce(created_by, bagic_created_by)', 'tgt': 'created_by_user_reference', 'cast': None},
            {'expr': 'effective_date', 'tgt': 'effective_date', 'cast': None},
            {'expr': 'email_communication', 'tgt': 'email_communication_reference', 'cast': None},
            {'expr': 'employee_company', 'tgt': 'employer_organisation_name', 'cast': None},
            {'expr': 'endorsement_invoice', 'tgt': 'endorsement_invoice_reference', 'cast': None},
            {'expr': 'type_of_endorsement', 'tgt': 'endorsement_type_code', 'cast': None},
            {'expr': 'unique_identification_code_for_endt', 'tgt': 'endorsement_unique_identification_code', 'cast': None},
            {'expr': 'insurance_company_name', 'tgt': 'expiring_policy_insurer_name', 'cast': None},
            {'expr': 'reference_details', 'tgt': 'external_reference_details', 'cast': None},
            {'expr': 'reference_id', 'tgt': 'external_reference_identifier', 'cast': None},
            {'expr': 'first_time_executed', 'tgt': 'first_year_indicator', 'cast': None},
            {'expr': 'global_account_policy', 'tgt': 'global_account_indicator', 'cast': None},
            {'expr': 'group_name', 'tgt': 'group_name', 'cast': None},
            {'expr': 'nature_of_groups', 'tgt': 'group_type', 'cast': None},
            {'expr': 'employee_code', 'tgt': 'insured_employee_code', 'cast': None},
            {'expr': 'unit', 'tgt': 'operating_unit_code', 'cast': None},
            {'expr': 'unique_identification_code_for_policy', 'tgt': 'policy_unique_identification_code', 'cast': None},
            {'expr': 'bill_to', 'tgt': 'premium_payer_reference', 'cast': None},
            {'expr': 'reference_no', 'tgt': 'premium_transaction_reference_number', 'cast': None},
            {'expr': 'program_id', 'tgt': 'programme_identifier', 'cast': None},
            {'expr': 'policy_plan', 'tgt': 'quoted_plan_code', 'cast': None},
            {'expr': 'policy_sub_status', 'tgt': 'quoted_policy_sub_status', 'cast': None},
            {'expr': 'policy_type', 'tgt': 'quoted_policy_type', 'cast': None},
            {'expr': 'entry_date', 'tgt': 'record_entry_date', 'cast': None},
            {'expr': 'renewal_applicable', 'tgt': 'renewal_applicable_indicator', 'cast': None},
            {'expr': 'rta_cluster_name_rn_exception', 'tgt': 'renewal_notice_exception_cluster_name', 'cast': None},
            {'expr': 'renewal_quote_generated', 'tgt': 'renewal_quote_generated_indicator', 'cast': None},
            {'expr': 'old_expiry_date', 'tgt': 'replaced_policy_expiry_date', 'cast': None},
            {'expr': 'old_inception_date', 'tgt': 'replaced_policy_inception_date', 'cast': None},
            {'expr': 'old_product_code', 'tgt': 'replaced_policy_product_code', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'requested_cover_end_date', 'cast': None},
            {'expr': 'policy_expiry_time', 'tgt': 'requested_cover_end_time', 'cast': None},
            {'expr': 'policy_inception_time', 'tgt': 'requested_cover_start_time', 'cast': None},
            {'expr': 'policy_sum_insured_in_base_currency', 'tgt': 'requested_sum_insured_in_base_currency', 'cast': None},
            {'expr': 'sum_insured_in_si_currency', 'tgt': 'requested_sum_insured_in_sum_insured_currency', 'cast': None},
            {'expr': 'policy_sum_insured_in_transaction_currency', 'tgt': 'requested_sum_insured_in_transaction_currency', 'cast': None},
            {'expr': 'reason_for_initiating_this_action', 'tgt': 'servicing_action_reason', 'cast': None},
            {'expr': 'source_of_business', 'tgt': 'source_of_business_code', 'cast': None},
            {'expr': 'policy_id', 'tgt': 'source_policy_identifier', 'cast': None},
            {'expr': 'policy_rid', 'tgt': 'source_record_identifier', 'cast': None},
            {'expr': 'bagic_contract_id', 'tgt': 'source_system_contract_identifier', 'cast': None},
            {'expr': 'bagic_endorsement_number', 'tgt': 'source_system_endorsement_number', 'cast': None},
            {'expr': 'sum_insured_currency', 'tgt': 'sum_insured_currency_code', 'cast': None},
            {'expr': 'sum_insured_currency_exchange_rate', 'tgt': 'sum_insured_currency_exchange_rate', 'cast': None},
            {'expr': 'type_of_tour', 'tgt': 'tour_type_code', 'cast': None},
            {'expr': 'transit_journey_cover', 'tgt': 'transit_journey_cover', 'cast': None},
            {'expr': 'underwriting_rqrd_flag', 'tgt': 'underwriting_referral_required_indicator', 'cast': None}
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
            {'expr': 'policy_duration', 'tgt': 'requested_policy_term', 'cast': None},
            {'expr': 'banca_policy', 'tgt': 'bancassurance_sourced_indicator', 'cast': None},
            {'expr': 'policy_reference_number', 'tgt': 'policy_reference_number', 'cast': None},
            {'expr': 'premium_options', 'tgt': 'premium_payment_option', 'cast': None},
            {'expr': 'coalesce(policyplan, policy_plan)', 'tgt': 'quoted_plan_code', 'cast': None},
            {'expr': 'coalesce(policy_type, typeofpolicy)', 'tgt': 'quoted_policy_type', 'cast': None},
            {'expr': 'reins_pending_indicator', 'tgt': 'reinsurance_placement_pending_indicator', 'cast': None},
            {'expr': 'policy_expiry_date', 'tgt': 'requested_cover_end_date', 'cast': None},
            {'expr': 'policy_expiry_time', 'tgt': 'requested_cover_end_time', 'cast': None},
            {'expr': 'policy_inception_time', 'tgt': 'requested_cover_start_time', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(w1_quotation_number),'') is not null then nullif(trim(w1_quotation_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'calculator_urn_number', 'tgt': 'premium_calculator_urn', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp',
        'alias': 't4',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'business_event', 'tgt': 'business_event_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_msp_imsd_inp_pv',
        'alias': 't5',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'endorsement_type', 'tgt': 'endorsement_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl',
        'alias': 't6',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'policy_id', 'tgt': 'source_policy_identifier', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop',
        'alias': 't7',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'event_code', 'tgt': 'quote_capture_event_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp',
        'alias': 't8',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'event_code', 'tgt': 'quote_capture_event_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY'
    }
] -%}
{%- set output_columns = ['lead_reference', 'prospect_reference', 'quote_remarks', 'quote_source', 'quote_status', 'requested_cover_start_date', 'requested_policy_term', 'requested_sum_insured', 'action_reason_text', 'bancassurance_sourced_indicator', 'billing_stake_code', 'business_event_type', 'business_type_code', 'cancelled_by_user_reference', 'cbm_reference_number', 'created_by_user_reference', 'effective_date', 'email_communication_reference', 'employer_organisation_name', 'endorsement_invoice_reference', 'endorsement_type', 'endorsement_type_code', 'endorsement_unique_identification_code', 'expiring_policy_insurer_name', 'external_reference_details', 'external_reference_identifier', 'first_year_indicator', 'global_account_indicator', 'group_name', 'group_type', 'insured_employee_code', 'intimation_date', 'operating_unit_code', 'policy_reference_number', 'policy_unique_identification_code', 'premium_calculator_urn', 'premium_payer_reference', 'premium_payment_mode', 'premium_payment_option', 'premium_transaction_reference_number', 'programme_identifier', 'quoted_plan_code', 'quoted_policy_sub_status', 'quoted_policy_type', 'quote_capture_event_code', 'record_entry_date', 'referral_indicator', 'reinsurance_placement_pending_indicator', 'renewal_applicable_indicator', 'renewal_notice_exception_cluster_name', 'renewal_quote_generated_indicator', 'replaced_policy_expiry_date', 'replaced_policy_inception_date', 'replaced_policy_product_code', 'requested_cover_end_date', 'requested_cover_end_time', 'requested_cover_start_time', 'requested_policy_term_unit', 'requested_sum_insured_in_base_currency', 'requested_sum_insured_in_sum_insured_currency', 'requested_sum_insured_in_transaction_currency', 'servicing_action_reason', 'source_of_business_code', 'source_policy_identifier', 'source_record_identifier', 'source_system_contract_identifier', 'source_system_endorsement_number', 'sum_insured_currency_code', 'sum_insured_currency_exchange_rate', 'tour_type_code', 'transit_journey_cover', 'underwriting_referral_required_indicator'] -%}
{%- set coalesce_rules = {
    'lead_reference': ['t1'],
    'prospect_reference': ['t1'],
    'quote_remarks': ['t1'],
    'quote_source': ['t0', 't1', 't2'],
    'quote_status': ['t0'],
    'requested_cover_start_date': ['t0', 't1', 't2'],
    'requested_policy_term': ['t0', 't1', 't2'],
    'requested_sum_insured': ['t1'],
    'action_reason_text': ['t1'],
    'bancassurance_sourced_indicator': ['t2'],
    'billing_stake_code': ['t0'],
    'business_event_type': ['t4'],
    'business_type_code': ['t1'],
    'cancelled_by_user_reference': ['t1'],
    'cbm_reference_number': ['t1'],
    'created_by_user_reference': ['t1'],
    'effective_date': ['t1'],
    'email_communication_reference': ['t1'],
    'employer_organisation_name': ['t1'],
    'endorsement_invoice_reference': ['t1'],
    'endorsement_type': ['t5'],
    'endorsement_type_code': ['t1'],
    'endorsement_unique_identification_code': ['t1'],
    'expiring_policy_insurer_name': ['t1'],
    'external_reference_details': ['t1'],
    'external_reference_identifier': ['t1'],
    'first_year_indicator': ['t1'],
    'global_account_indicator': ['t1'],
    'group_name': ['t1'],
    'group_type': ['t1'],
    'insured_employee_code': ['t1'],
    'intimation_date': ['t0'],
    'operating_unit_code': ['t1'],
    'policy_reference_number': ['t2'],
    'policy_unique_identification_code': ['t1'],
    'premium_calculator_urn': ['t3'],
    'premium_payer_reference': ['t1'],
    'premium_payment_mode': ['t0'],
    'premium_payment_option': ['t2'],
    'premium_transaction_reference_number': ['t1'],
    'programme_identifier': ['t1'],
    'quoted_plan_code': ['t1', 't2'],
    'quoted_policy_sub_status': ['t1'],
    'quoted_policy_type': ['t1', 't2'],
    'quote_capture_event_code': ['t7', 't8'],
    'record_entry_date': ['t1'],
    'referral_indicator': ['t0'],
    'reinsurance_placement_pending_indicator': ['t2'],
    'renewal_applicable_indicator': ['t1'],
    'renewal_notice_exception_cluster_name': ['t1'],
    'renewal_quote_generated_indicator': ['t1'],
    'replaced_policy_expiry_date': ['t1'],
    'replaced_policy_inception_date': ['t1'],
    'replaced_policy_product_code': ['t1'],
    'requested_cover_end_date': ['t0', 't1', 't2'],
    'requested_cover_end_time': ['t1', 't2'],
    'requested_cover_start_time': ['t1', 't2'],
    'requested_policy_term_unit': ['t0'],
    'requested_sum_insured_in_base_currency': ['t1'],
    'requested_sum_insured_in_sum_insured_currency': ['t1'],
    'requested_sum_insured_in_transaction_currency': ['t1'],
    'servicing_action_reason': ['t1'],
    'source_of_business_code': ['t1'],
    'source_policy_identifier': ['t1', 't6'],
    'source_record_identifier': ['t1'],
    'source_system_contract_identifier': ['t1'],
    'source_system_endorsement_number': ['t1'],
    'sum_insured_currency_code': ['t1'],
    'sum_insured_currency_exchange_rate': ['t1'],
    'tour_type_code': ['t1'],
    'transit_journey_cover': ['t1'],
    'underwriting_referral_required_indicator': ['t1']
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
