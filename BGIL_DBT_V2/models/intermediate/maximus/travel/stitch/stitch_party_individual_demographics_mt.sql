{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_INDIVIDUAL_DEMOGRAPHICS_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_individual_demographics, the single source_model of sat_party_individual_demographics_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'education', 'tgt': 'educational_qualification', 'cast': None},
            {'expr': 'father_name', 'tgt': 'father_name', 'cast': None},
            {'expr': 'marital_status', 'tgt': 'marital_status', 'cast': None},
            {'expr': 'spouse_name', 'tgt': 'spouse_name', 'cast': None},
            {'expr': 'date_of_marriage', 'tgt': 'date_of_marriage', 'cast': 'timestamp_ntz'},
            {'expr': 'coalesce(mothers_maiden_name, mother_maiden_name)', 'tgt': 'mother_maiden_name', 'cast': None},
            {'expr': 'number_of_daughters', 'tgt': 'number_of_daughters', 'cast': None},
            {'expr': 'number_of_son', 'tgt': 'number_of_sons', 'cast': None},
            {'expr': 'other_relationship', 'tgt': 'other_relationship_description', 'cast': None},
            {'expr': 'personal_details', 'tgt': 'personal_details_description', 'cast': None},
            {'expr': 'relationship', 'tgt': 'relationship_to_primary_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(education, educational_qualification)', 'tgt': 'educational_qualification', 'cast': None},
            {'expr': 'father_name', 'tgt': 'father_name', 'cast': None},
            {'expr': 'highest_qualification_details', 'tgt': 'highest_degree', 'cast': None},
            {'expr': 'marital_status', 'tgt': 'marital_status', 'cast': None},
            {'expr': 'spouse_name', 'tgt': 'spouse_name', 'cast': None},
            {'expr': 'number_of_years_residing_in_the_city_of_residence', 'tgt': 'years_in_city', 'cast': None},
            {'expr': 'board_name_for_basic_qualification', 'tgt': 'basic_qualification_board_name', 'cast': None},
            {'expr': 'basic_qualifications_details', 'tgt': 'basic_qualification_details', 'cast': None},
            {'expr': 'roll_no_for_basic_qualification', 'tgt': 'basic_qualification_roll_number', 'cast': None},
            {'expr': 'date_of_marriage', 'tgt': 'date_of_marriage', 'cast': 'timestamp_ntz'},
            {'expr': 'institute_name', 'tgt': 'educational_institute_name', 'cast': None},
            {'expr': 'coalesce(mothers_maiden_name, mother_maiden_name)', 'tgt': 'mother_maiden_name', 'cast': None},
            {'expr': 'nominee_details', 'tgt': 'nominee_details_description', 'cast': None},
            {'expr': 'number_of_daughters', 'tgt': 'number_of_daughters', 'cast': None},
            {'expr': 'number_of_son', 'tgt': 'number_of_sons', 'cast': None},
            {'expr': 'other_qualification', 'tgt': 'other_qualification_description', 'cast': None},
            {'expr': 'other_relationship', 'tgt': 'other_relationship_description', 'cast': None},
            {'expr': 'personal_details', 'tgt': 'personal_details_description', 'cast': None},
            {'expr': 'professional_qualification', 'tgt': 'professional_qualification', 'cast': None},
            {'expr': 'qualifications_details', 'tgt': 'qualification_details', 'cast': None},
            {'expr': 'month_of_passing', 'tgt': 'qualification_month_of_passing', 'cast': None},
            {'expr': 'relationship', 'tgt': 'relationship_to_primary_insured', 'cast': None},
            {'expr': 'year_of_passing', 'tgt': 'year_of_passing_qualification', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(customerid),'') is not null then nullif(trim(customerid), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'customer_age_slab', 'tgt': 'age_band', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['educational_qualification', 'father_name', 'highest_degree', 'marital_status', 'spouse_name', 'years_in_city', 'age_band', 'basic_qualification_board_name', 'basic_qualification_details', 'basic_qualification_roll_number', 'date_of_marriage', 'educational_institute_name', 'mother_maiden_name', 'nominee_details_description', 'number_of_daughters', 'number_of_sons', 'other_qualification_description', 'other_relationship_description', 'personal_details_description', 'professional_qualification', 'qualification_details', 'qualification_month_of_passing', 'relationship_to_primary_insured', 'year_of_passing_qualification'] -%}
{%- set coalesce_rules = {
    'educational_qualification': ['t0', 't1'],
    'father_name': ['t0', 't1'],
    'highest_degree': ['t1'],
    'marital_status': ['t0', 't1'],
    'spouse_name': ['t0', 't1'],
    'years_in_city': ['t1'],
    'age_band': ['t2'],
    'basic_qualification_board_name': ['t1'],
    'basic_qualification_details': ['t1'],
    'basic_qualification_roll_number': ['t1'],
    'date_of_marriage': ['t0', 't1'],
    'educational_institute_name': ['t1'],
    'mother_maiden_name': ['t0', 't1'],
    'nominee_details_description': ['t1'],
    'number_of_daughters': ['t0', 't1'],
    'number_of_sons': ['t0', 't1'],
    'other_qualification_description': ['t1'],
    'other_relationship_description': ['t0', 't1'],
    'personal_details_description': ['t0', 't1'],
    'professional_qualification': ['t1'],
    'qualification_details': ['t1'],
    'qualification_month_of_passing': ['t1'],
    'relationship_to_primary_insured': ['t0', 't1'],
    'year_of_passing_qualification': ['t1']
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
