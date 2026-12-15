{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_LEGAL_PANEL_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_legal_panel, the single source_model of sat_party_legal_panel_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'type_of_lawyer', 'tgt': 'advocate_type', 'cast': None},
            {'expr': 'enrolled_with_name_of_state_bar_association', 'tgt': 'bar_council_name', 'cast': None},
            {'expr': 'enrollment_id', 'tgt': 'bar_enrolment_number', 'cast': None},
            {'expr': 'no_of_juniors', 'tgt': 'juniors_count', 'cast': None},
            {'expr': 'category_of_appointment', 'tgt': 'panel_category', 'cast': None},
            {'expr': 'no_of_current_cases', 'tgt': 'pendingcasescount', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'average_bagic_allocationfor_bagic', 'tgt': 'averageinsurercaseallocationcount', 'cast': None},
            {'expr': 'average_bagic_allocationtotal', 'tgt': 'averagetotalcaseallocationcount', 'cast': None},
            {'expr': 'court_bench_name', 'tgt': 'courtbenchname', 'cast': None},
            {'expr': 'court_name', 'tgt': 'courtname', 'cast': None},
            {'expr': 'mapped_with_ecourt', 'tgt': 'ecourtmappedindicator', 'cast': None},
            {'expr': 'no_of_mact_case_handled_other_company', 'tgt': 'mact_cases_handled_other_company_count', 'cast': None},
            {'expr': 'no_of_briefs', 'tgt': 'noofbriefs', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['advocate_type', 'bar_council_name', 'bar_enrolment_number', 'juniors_count', 'panel_category', 'pendingcasescount', 'averageinsurercaseallocationcount', 'averagetotalcaseallocationcount', 'courtbenchname', 'courtname', 'ecourtmappedindicator', 'mact_cases_handled_other_company_count', 'noofbriefs'] -%}
{%- set coalesce_rules = {
    'advocate_type': ['t0'],
    'bar_council_name': ['t0'],
    'bar_enrolment_number': ['t0'],
    'juniors_count': ['t0'],
    'panel_category': ['t0'],
    'pendingcasescount': ['t0'],
    'averageinsurercaseallocationcount': ['t1'],
    'averagetotalcaseallocationcount': ['t1'],
    'courtbenchname': ['t1'],
    'courtname': ['t1'],
    'ecourtmappedindicator': ['t1'],
    'mact_cases_handled_other_company_count': ['t1'],
    'noofbriefs': ['t1']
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
