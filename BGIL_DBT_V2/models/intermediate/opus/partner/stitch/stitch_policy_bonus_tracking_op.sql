{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for POLICY_BONUS_TRACKING_OP (Opus Partner), POLICY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__policy_bonus_tracking, the single source_model of sat_policy_bonus_tracking_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't0',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'pre_pol_ncb_per', 'tgt': 'cumulative_bonus_percentage', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't1',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'cumulative_amt', 'tgt': 'bonus_amount', 'cast': None},
            {'expr': 'cumulative_bnouz_per', 'tgt': 'cumulative_bonus_percentage', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hlt_ensure_mem_dtls',
        'alias': 't2',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'previous_cum_bonus', 'tgt': 'bonus_amount', 'cast': None}
        ],
        'source_tag': 'BJAZ_HLT_ENSURE_MEM_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't3',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'bonus_si', 'tgt': 'bonus_amount', 'cast': None},
            {'expr': 'cumm_bonus_per', 'tgt': 'cumulative_bonus_percentage', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_pa_detl_extn',
        'alias': 't4',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'cummulative_bonus', 'tgt': 'bonus_amount', 'cast': None}
        ],
        'source_tag': 'BJAZ_PA_DETL_EXTN'
    },
    {
        'model': 'stg_op__bjaz_sh_mem_dtls_extn',
        'alias': 't5',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'cumm_bonus', 'tgt': 'bonus_amount', 'cast': None},
            {'expr': 'cumm_bonus_per', 'tgt': 'cumulative_bonus_percentage', 'cast': None}
        ],
        'source_tag': 'BJAZ_SH_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't6',
        'key_expr': 'contract_id',
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'cumulative_amt', 'tgt': 'bonus_amount', 'cast': None},
            {'expr': 'cumulative_bnouz_per', 'tgt': 'cumulative_bonus_percentage', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    }
] -%}
{%- set output_columns = ['bonus_amount', 'cumulative_bonus_percentage'] -%}
{%- set coalesce_rules = {
    'bonus_amount': ['t1', 't2', 't3', 't4', 't5', 't6'],
    'cumulative_bonus_percentage': ['t0', 't1', 't3', 't5', 't6']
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
