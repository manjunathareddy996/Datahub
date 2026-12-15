{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_FINANCIAL_PROFILE_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_financial_profile, the single source_model of sat_party_financial_profile_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'creditscore', 'tgt': 'credit_score', 'cast': None},
            {'expr': 'customer_income_segment', 'tgt': 'income_segment', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'income_source', 'tgt': 'income_source', 'cast': None},
            {'expr': 'banking_details', 'tgt': 'banking_details_narrative', 'cast': None},
            {'expr': 'cheque_receipting_blocked', 'tgt': 'cheque_receipting_blocked_indicator', 'cast': None},
            {'expr': 'remarks_for_cheque_receipting_blocked', 'tgt': 'cheque_receipting_block_reason', 'cast': None},
            {'expr': 'credit_card_details', 'tgt': 'credit_card_details_narrative', 'cast': None},
            {'expr': 'credit_limit_cin_no', 'tgt': 'credit_limit_reference', 'cast': None},
            {'expr': 'hni_flag', 'tgt': 'high_net_worth_individual_indicator', 'cast': None},
            {'expr': 'filed_it_last_2_years', 'tgt': 'income_tax_return_filed_last_two_years_indicator', 'cast': None},
            {'expr': 'monthly_income', 'tgt': 'monthly_income_declared', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'banking_details', 'tgt': 'banking_details_narrative', 'cast': None},
            {'expr': 'credit_card_details', 'tgt': 'credit_card_details_narrative', 'cast': None},
            {'expr': 'credit_limit_cin_no', 'tgt': 'credit_limit_reference', 'cast': None},
            {'expr': 'filed_it_last_2_years', 'tgt': 'income_tax_return_filed_last_two_years_indicator', 'cast': None},
            {'expr': 'lower_tds_certificate', 'tgt': 'lower_tds_certificate_reference', 'cast': None},
            {'expr': 'monthly_income', 'tgt': 'monthly_income_declared', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['credit_score', 'income_source', 'banking_details_narrative', 'cheque_receipting_blocked_indicator', 'cheque_receipting_block_reason', 'credit_card_details_narrative', 'credit_limit_reference', 'high_net_worth_individual_indicator', 'income_segment', 'income_tax_return_filed_last_two_years_indicator', 'lower_tds_certificate_reference', 'monthly_income_declared'] -%}
{%- set coalesce_rules = {
    'credit_score': ['t0'],
    'income_source': ['t1'],
    'banking_details_narrative': ['t1', 't2'],
    'cheque_receipting_blocked_indicator': ['t1'],
    'cheque_receipting_block_reason': ['t1'],
    'credit_card_details_narrative': ['t1', 't2'],
    'credit_limit_reference': ['t1', 't2'],
    'high_net_worth_individual_indicator': ['t1'],
    'income_segment': ['t0'],
    'income_tax_return_filed_last_two_years_indicator': ['t1', 't2'],
    'lower_tds_certificate_reference': ['t2'],
    'monthly_income_declared': ['t1', 't2']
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
