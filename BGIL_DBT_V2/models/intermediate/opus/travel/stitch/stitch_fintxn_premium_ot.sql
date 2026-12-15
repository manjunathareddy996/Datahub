{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for FINTXN_PREMIUM_OT (Opus Travel), FINANCIAL_TRANSACTION grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__fintxn_premium, the single source_model of sat_fintxn_premium_ot.
{%- set sources = [
    {
        'model': 'stg_ot__ba_trv_data_policy_dtls',
        'alias': 't0',
        'key_expr': 'transaction_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'payment_mode', 'tgt': 'collection_mode', 'cast': None},
            {'expr': 'discount_amt', 'tgt': 'discount_amount', 'cast': None},
            {'expr': 'discount_per', 'tgt': 'discount_percentage', 'cast': None},
            {'expr': 'final_premium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'loading_amt', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'net_premium', 'tgt': 'net_premium', 'cast': None},
            {'expr': 'sp_discount_per', 'tgt': 'special_discount_percentage', 'cast': None},
            {'expr': 'sp_discount_amt', 'tgt': 'special_discount_amount', 'cast': None}
        ],
        'source_tag': 'BA_TRV_DATA_POLICY_DTLS'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't1',
        'key_expr': 'transactionid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'policy_premium', 'tgt': 'base_premium', 'cast': None},
            {'expr': 'paymentmode', 'tgt': 'collection_mode', 'cast': None},
            {'expr': 'discount', 'tgt': 'discount_amount', 'cast': None},
            {'expr': 'totalpremium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'loading', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'spdiscount', 'tgt': 'special_discount_amount', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_log_table',
        'alias': 't2',
        'key_expr': 'policynumber',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'paymentmode', 'tgt': 'collection_mode', 'cast': None},
            {'expr': 'discount', 'tgt': 'discount_amount', 'cast': None},
            {'expr': 'grosspremium', 'tgt': 'gross_premium', 'cast': None},
            {'expr': 'loading', 'tgt': 'loading_amount', 'cast': None},
            {'expr': 'spdiscount', 'tgt': 'special_discount_amount', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_LOG_TABLE'
    }
] -%}
{%- set output_columns = ['base_premium', 'collection_mode', 'discount_amount', 'discount_percentage', 'gross_premium', 'loading_amount', 'net_premium', 'special_discount_amount', 'special_discount_percentage'] -%}
{%- set coalesce_rules = {
    'base_premium': ['t1'],
    'collection_mode': ['t0', 't1', 't2'],
    'discount_amount': ['t0', 't1', 't2'],
    'discount_percentage': ['t0'],
    'gross_premium': ['t0', 't1', 't2'],
    'loading_amount': ['t0', 't1', 't2'],
    'net_premium': ['t0'],
    'special_discount_amount': ['t0', 't1', 't2'],
    'special_discount_percentage': ['t0']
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
