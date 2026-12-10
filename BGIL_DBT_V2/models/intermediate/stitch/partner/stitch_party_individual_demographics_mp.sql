{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_INDIVIDUAL_DEMOGRAPHICS_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_individual_demographics, the single source_model of sat_party_individual_demographics_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd',
        'alias': 't0',
        'key_expr': 'party_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'monthly_income', 'tgt': 'annual_income', 'cast': None},
            {'expr': 'designation', 'tgt': 'designation', 'cast': None},
            {'expr': 'educational_qualification', 'tgt': 'educational_qualification', 'cast': None},
            {'expr': 'father_name', 'tgt': 'father_name', 'cast': None},
            {'expr': 'highest_qualification_details', 'tgt': 'highest_degree', 'cast': None},
            {'expr': 'marital_status', 'tgt': 'marital_status', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupationcode', 'cast': None},
            {'expr': 'primary_profession', 'tgt': 'occupation_description', 'cast': None},
            {'expr': 'spouse_name', 'tgt': 'spouse_name', 'cast': None},
            {'expr': 'do_you_have_2_wheeler4_wheeler', 'tgt': 'vehicle_owned_indicator', 'cast': None},
            {'expr': 'number_of_years_residing_in_the_city_of_residence', 'tgt': 'years_in_city', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['annual_income', 'designation', 'educational_qualification', 'father_name', 'highest_degree', 'marital_status', 'occupationcode', 'occupation_description', 'spouse_name', 'vehicle_owned_indicator', 'years_in_city'] -%}
{%- set coalesce_rules = {
    'annual_income': ['t1'],
    'designation': ['t1'],
    'educational_qualification': ['t1'],
    'father_name': ['t1'],
    'highest_degree': ['t1'],
    'marital_status': ['t1'],
    'occupationcode': ['t0', 't1'],
    'occupation_description': ['t1'],
    'spouse_name': ['t1'],
    'vehicle_owned_indicator': ['t1'],
    'years_in_city': ['t1']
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
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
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
