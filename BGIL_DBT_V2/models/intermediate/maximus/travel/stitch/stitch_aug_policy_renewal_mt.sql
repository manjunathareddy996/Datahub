{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_POLICY_RENEWAL_MT (Maximus Travel), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__aug_policy_renewal, the single source_model of sat_aug_policy_renewal_mt.
{%- set sources = [
    {
        'model': 'stg_mt__uwr_pol',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(policy_number),'') is not null then nullif(trim(policy_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'renewal_flag', 'tgt': 'renewal_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'insurance_company_name', 'tgt': 'expiring_policy_insurer_name', 'cast': None},
            {'expr': 'renewal_applicable', 'tgt': 'renewal_applicable_indicator', 'cast': None},
            {'expr': 'rta_cluster_name_rn_exception', 'tgt': 'renewal_notice_exception_cluster_name', 'cast': None},
            {'expr': 'renewal_quote_generated', 'tgt': 'renewal_quote_generated_indicator', 'cast': None},
            {'expr': 'old_expiry_date', 'tgt': 'replaced_policy_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'old_inception_date', 'tgt': 'replaced_policy_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'old_product_code', 'tgt': 'replaced_policy_product_code', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['expiring_policy_insurer_name', 'renewal_applicable_indicator', 'renewal_indicator', 'renewal_notice_exception_cluster_name', 'renewal_quote_generated_indicator', 'replaced_policy_expiry_date', 'replaced_policy_inception_date', 'replaced_policy_product_code'] -%}
{%- set coalesce_rules = {
    'expiring_policy_insurer_name': ['t1'],
    'renewal_applicable_indicator': ['t1'],
    'renewal_indicator': ['t0'],
    'renewal_notice_exception_cluster_name': ['t1'],
    'renewal_quote_generated_indicator': ['t1'],
    'replaced_policy_expiry_date': ['t1'],
    'replaced_policy_inception_date': ['t1'],
    'replaced_policy_product_code': ['t1']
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
