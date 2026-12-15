{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_PAYOUT_PROFILE_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_payout_profile, the single source_model of sat_party_payout_profile_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'gst_payment_flag', 'tgt': 'gst_applicable_indicator', 'cast': None},
            {'expr': 'agent_float_access', 'tgt': 'float_account_access_indicator', 'cast': None},
            {'expr': 'lower_tds_certificate', 'tgt': 'lower_tds_certificate_reference', 'cast': None},
            {'expr': 'applicable_for_reward', 'tgt': 'reward_eligible_indicator', 'cast': None},
            {'expr': 'tds_code', 'tgt': 'tds_code', 'cast': None},
            {'expr': 'tds_code_desc', 'tgt': 'tds_code_description', 'cast': None},
            {'expr': 'tds_details', 'tgt': 'tds_details_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'tds_code', 'tgt': 'tds_code', 'cast': None},
            {'expr': 'tds_code_desc', 'tgt': 'tds_code_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['gst_applicable_indicator', 'float_account_access_indicator', 'lower_tds_certificate_reference', 'reward_eligible_indicator', 'tds_code', 'tds_code_description', 'tds_details_description'] -%}
{%- set coalesce_rules = {
    'gst_applicable_indicator': ['t0'],
    'float_account_access_indicator': ['t0'],
    'lower_tds_certificate_reference': ['t0'],
    'reward_eligible_indicator': ['t0'],
    'tds_code': ['t0', 't1'],
    'tds_code_description': ['t0', 't1'],
    'tds_details_description': ['t0']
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
