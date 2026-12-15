{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_CHANNEL_OP (Opus Partner), DISTRIBUTION_CHANNEL grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__aug_channel, the single source_model of sat_aug_channel_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_intermediary',
        'alias': 't0',
        'key_expr': 'intermediary_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'block_for_receipt', 'tgt': 'blocked_for_receipt_indicator', 'cast': None},
            {'expr': 'fin_sub_channel_code', 'tgt': 'finance_sub_channel_code', 'cast': None},
            {'expr': 'green_channel_imd', 'tgt': 'green_channel_indicator', 'cast': None},
            {'expr': 'imdflag', 'tgt': 'imdflag', 'cast': None},
            {'expr': 'new_imd_type', 'tgt': 'new_imd_type', 'cast': None},
            {'expr': 'new_bc', 'tgt': 'revised_channel_code', 'cast': None},
            {'expr': 'spl_inter_code', 'tgt': 'special_intermediary_code', 'cast': None},
            {'expr': 'subimd_yn', 'tgt': 'subimd_yn', 'cast': None}
        ],
        'source_tag': 'BJAZ_INTERMEDIARY'
    },
    {
        'model': 'stg_op__bjaz_clm_supp_extn',
        'alias': 't1',
        'key_expr': 'imd_code',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'sub_imd_code', 'tgt': 'sub_imd_code', 'cast': None}
        ],
        'source_tag': 'BJAZ_CLM_SUPP_EXTN'
    }
] -%}
{%- set output_columns = ['blocked_for_receipt_indicator', 'finance_sub_channel_code', 'green_channel_indicator', 'imdflag', 'new_imd_type', 'revised_channel_code', 'special_intermediary_code', 'subimd_yn', 'sub_imd_code'] -%}
{%- set coalesce_rules = {
    'blocked_for_receipt_indicator': ['t0'],
    'finance_sub_channel_code': ['t0'],
    'green_channel_indicator': ['t0'],
    'imdflag': ['t0'],
    'new_imd_type': ['t0'],
    'revised_channel_code': ['t0'],
    'special_intermediary_code': ['t0'],
    'subimd_yn': ['t0'],
    'sub_imd_code': ['t1']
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
