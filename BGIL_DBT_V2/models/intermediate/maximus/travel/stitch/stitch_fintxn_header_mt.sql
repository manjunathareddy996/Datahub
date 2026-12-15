{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for FINTXN_HEADER_MT (Maximus Travel), FINANCIAL_TRANSACTION grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__fintxn_header, the single source_model of sat_fintxn_header_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmpay_payp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w1_claimpaymentid),'') is not null then 'PAY:' || nullif(trim(w1_claimpaymentid), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'reference_id', 'tgt': 'source_reference_number', 'cast': None},
            {'expr': 'reference_type', 'tgt': 'source_reference_type', 'cast': None},
            {'expr': 'transactionid', 'tgt': 'transaction_number', 'cast': None},
            {'expr': 'payment_transaction_type', 'tgt': 'transaction_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_PAYMENT_PAYMENTPROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol_policy_payment_information',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(transaction_id),'') is not null then nullif(trim(transaction_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'sub_code', 'tgt': 'org_unit_code', 'cast': None},
            {'expr': 'collection_source', 'tgt': 'transaction_channel', 'cast': None},
            {'expr': 'transaction_date', 'tgt': 'transaction_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PAYMENT_INFORMATION'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w1_policy_number),''), nullif(trim(foreign_key),'')) is not null then 'POLPREM:' || coalesce(nullif(trim(w1_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'transaction_id', 'tgt': 'transaction_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(w0_policy_quote_number),'') is not null then 'QUOTEPREM:' || nullif(trim(w0_policy_quote_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'transaction_id', 'tgt': 'transaction_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['org_unit_code', 'source_reference_number', 'source_reference_type', 'transaction_channel', 'transaction_date', 'transaction_number', 'transaction_type'] -%}
{%- set coalesce_rules = {
    'org_unit_code': ['t1'],
    'source_reference_number': ['t0'],
    'source_reference_type': ['t0'],
    'transaction_channel': ['t1'],
    'transaction_date': ['t1'],
    'transaction_number': ['t0', 't2', 't3'],
    'transaction_type': ['t0']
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
