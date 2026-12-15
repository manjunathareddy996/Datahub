{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_PAYOUT_PROFILE_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_payout_profile, the single source_model of sat_party_payout_profile_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_msdp_pv',
        'alias': 't0',
        'key_expr': 'foreign_key',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'tax_to_deduct', 'tgt': 'tdsapplicableindicator', 'cast': None},
            {'expr': 'tds_rate', 'tgt': 'tds_rate', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'gst_payment_flag', 'tgt': 'gst_applicable_indicator', 'cast': None},
            {'expr': 'hold_payment_info', 'tgt': 'payoutholdreason', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_msdp_pv',
        'alias': 't2',
        'key_expr': 'foreign_key',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'acc_code_cr', 'tgt': 'defaultcreditglaccountcode', 'cast': None},
            {'expr': 'acc_code_dr', 'tgt': 'defaultdebitglaccountcode', 'cast': None},
            {'expr': 'payee_type', 'tgt': 'payeetype', 'cast': None},
            {'expr': '(certificate_issue_date)::timestamp_ntz', 'tgt': 'tdscertificateissuedate', 'cast': None},
            {'expr': 'tds_certificate_no', 'tgt': 'tdscertificatenumber', 'cast': None},
            {'expr': 'certificate_type', 'tgt': 'tdscertificatetype', 'cast': None},
            {'expr': 'tds_section_code', 'tgt': 'tdssectioncode', 'cast': None}
        ],
        'source_tag': 'pd_prop_msdp_pv'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't3',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'agent_float_access', 'tgt': 'float_account_access_indicator', 'cast': None},
            {'expr': 'nf_balance_will_be_replenished_after_clearance_of_receipts', 'tgt': 'floatreplenishmentcondition', 'cast': None},
            {'expr': 'interim_payment', 'tgt': 'interimpaymentindicator', 'cast': None},
            {'expr': 'lower_tds_certificate', 'tgt': 'lower_tds_certificate_reference', 'cast': None},
            {'expr': 'pay_claims_cancel_monthly', 'tgt': 'payclaimscancelmonthlyindicator', 'cast': None},
            {'expr': 'pay_code', 'tgt': 'payeecode', 'cast': None},
            {'expr': 'payee', 'tgt': 'payeename', 'cast': None},
            {'expr': 'payment_details', 'tgt': 'paymentdetailsdescription', 'cast': None},
            {'expr': 'payment_mode', 'tgt': 'payment_mode', 'cast': None},
            {'expr': 'payment_plan', 'tgt': 'paymentplan', 'cast': None},
            {'expr': 'payment_schedule', 'tgt': 'paymentschedule', 'cast': None},
            {'expr': 'applicable_for_reward', 'tgt': 'reward_scheme_applicable_indicator', 'cast': None},
            {'expr': 'service_tax', 'tgt': 'servicetaxapplicableindicator', 'cast': None},
            {'expr': 'tds_code', 'tgt': 'tds_code', 'cast': None},
            {'expr': 'tds_code_desc', 'tgt': 'tds_code_description', 'cast': None},
            {'expr': 'tds_details', 'tgt': 'tdsdetaildescription', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['gst_applicable_indicator', 'payoutholdreason', 'tdsapplicableindicator', 'tds_rate', 'defaultcreditglaccountcode', 'defaultdebitglaccountcode', 'float_account_access_indicator', 'floatreplenishmentcondition', 'interimpaymentindicator', 'lower_tds_certificate_reference', 'payclaimscancelmonthlyindicator', 'payeecode', 'payeename', 'payeetype', 'paymentdetailsdescription', 'payment_mode', 'paymentplan', 'paymentschedule', 'reward_scheme_applicable_indicator', 'servicetaxapplicableindicator', 'tdscertificateissuedate', 'tdscertificatenumber', 'tdscertificatetype', 'tds_code', 'tds_code_description', 'tdsdetaildescription', 'tdssectioncode'] -%}
{%- set coalesce_rules = {
    'gst_applicable_indicator': ['t1'],
    'payoutholdreason': ['t1'],
    'tdsapplicableindicator': ['t0'],
    'tds_rate': ['t0'],
    'defaultcreditglaccountcode': ['t2'],
    'defaultdebitglaccountcode': ['t2'],
    'float_account_access_indicator': ['t3'],
    'floatreplenishmentcondition': ['t3'],
    'interimpaymentindicator': ['t3'],
    'lower_tds_certificate_reference': ['t3'],
    'payclaimscancelmonthlyindicator': ['t3'],
    'payeecode': ['t3'],
    'payeename': ['t3'],
    'payeetype': ['t2'],
    'paymentdetailsdescription': ['t3'],
    'payment_mode': ['t3'],
    'paymentplan': ['t3'],
    'paymentschedule': ['t3'],
    'reward_scheme_applicable_indicator': ['t3'],
    'servicetaxapplicableindicator': ['t3'],
    'tdscertificateissuedate': ['t2'],
    'tdscertificatenumber': ['t2'],
    'tdscertificatetype': ['t2'],
    'tds_code': ['t3'],
    'tds_code_description': ['t3'],
    'tdsdetaildescription': ['t3'],
    'tdssectioncode': ['t2']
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
