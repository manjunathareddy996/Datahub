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
    },
    {
        'model': 'stg_mp__pd_prop_msdp_pv',
        'alias': 't2',
        'key_expr': 'foreign_key',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'from_income', 'tgt': 'incomebandlowerbound', 'cast': None},
            {'expr': 'to_income', 'tgt': 'incomebandupperbound', 'cast': None}
        ],
        'source_tag': 'pd_prop_msdp_pv'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't3',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'basic_qualifications_details', 'tgt': 'basicqualificationdetails', 'cast': None},
            {'expr': 'roll_no_for_basic_qualification', 'tgt': 'basic_qualification_roll_number', 'cast': None},
            {'expr': 'institute_name', 'tgt': 'educationinstitutename', 'cast': None},
            {'expr': 'fatherspouse_name', 'tgt': 'fatherorspousename', 'cast': None},
            {'expr': 'date_of_marriage', 'tgt': 'marriage_anniversary_date', 'cast': None},
            {'expr': 'matriculat', 'tgt': 'matriculationqualificationdetail', 'cast': None},
            {'expr': 'monthly_gross_income', 'tgt': 'monthlygrossincome', 'cast': None},
            {'expr': 'mothers_maiden_name', 'tgt': 'mothersmaidenname', 'cast': None},
            {'expr': 'number_of_daughters', 'tgt': 'number_of_daughters', 'cast': None},
            {'expr': 'number_of_son', 'tgt': 'number_of_sons', 'cast': None},
            {'expr': 'occupation_list', 'tgt': 'occupationlist', 'cast': None},
            {'expr': 'other_occupation', 'tgt': 'otheroccupation', 'cast': None},
            {'expr': 'other_qualification', 'tgt': 'otherqualification', 'cast': None},
            {'expr': 'personal_details', 'tgt': 'personal_details_description', 'cast': None},
            {'expr': 'postgrad', 'tgt': 'postgraduate_qualification', 'cast': None},
            {'expr': 'professional_qualification', 'tgt': 'professional_qualification', 'cast': None},
            {'expr': 'board_name_for_basic_qualification', 'tgt': 'qualificationboardname', 'cast': None},
            {'expr': 'qualification_details', 'tgt': 'qualificationdetail', 'cast': None},
            {'expr': 'month_of_passing', 'tgt': 'qualificationpassingmonth', 'cast': None},
            {'expr': 'undergrad', 'tgt': 'undergraduate_qualification', 'cast': None},
            {'expr': 'year_of_passing', 'tgt': 'year_of_passing_qualification', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['annual_income', 'designation', 'educational_qualification', 'father_name', 'highest_degree', 'marital_status', 'occupationcode', 'occupation_description', 'spouse_name', 'vehicle_owned_indicator', 'years_in_city', 'basicqualificationdetails', 'basic_qualification_roll_number', 'educationinstitutename', 'fatherorspousename', 'incomebandlowerbound', 'incomebandupperbound', 'marriage_anniversary_date', 'matriculationqualificationdetail', 'monthlygrossincome', 'mothersmaidenname', 'number_of_daughters', 'number_of_sons', 'occupationlist', 'otheroccupation', 'otherqualification', 'personal_details_description', 'postgraduate_qualification', 'professional_qualification', 'qualificationboardname', 'qualificationdetail', 'qualificationpassingmonth', 'undergraduate_qualification', 'year_of_passing_qualification'] -%}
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
    'years_in_city': ['t1'],
    'basicqualificationdetails': ['t3'],
    'basic_qualification_roll_number': ['t3'],
    'educationinstitutename': ['t3'],
    'fatherorspousename': ['t3'],
    'incomebandlowerbound': ['t2'],
    'incomebandupperbound': ['t2'],
    'marriage_anniversary_date': ['t3'],
    'matriculationqualificationdetail': ['t3'],
    'monthlygrossincome': ['t3'],
    'mothersmaidenname': ['t3'],
    'number_of_daughters': ['t3'],
    'number_of_sons': ['t3'],
    'occupationlist': ['t3'],
    'otheroccupation': ['t3'],
    'otherqualification': ['t3'],
    'personal_details_description': ['t3'],
    'postgraduate_qualification': ['t3'],
    'professional_qualification': ['t3'],
    'qualificationboardname': ['t3'],
    'qualificationdetail': ['t3'],
    'qualificationpassingmonth': ['t3'],
    'undergraduate_qualification': ['t3'],
    'year_of_passing_qualification': ['t3']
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
