{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_EMPLOYMENT_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_employment, the single source_model of sat_party_employment_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'occupation', 'tgt': 'occupation_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'employer_name', 'tgt': 'employer_name', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupation_description', 'cast': None},
            {'expr': 'certification_no', 'tgt': 'professional_registration_number', 'cast': None},
            {'expr': 'employers_details', 'tgt': 'employer_details_narrative', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'occupation', 'tgt': 'occupation_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'employer_name', 'tgt': 'employer_name', 'cast': None},
            {'expr': 'occupation_list', 'tgt': 'occupation_code', 'cast': None},
            {'expr': 'occupation', 'tgt': 'occupation_description', 'cast': None},
            {'expr': 'certification_no', 'tgt': 'professional_registration_number', 'cast': None},
            {'expr': 'employers_details', 'tgt': 'employer_details_narrative', 'cast': None},
            {'expr': 'primary_profession', 'tgt': 'primary_profession', 'cast': None},
            {'expr': 'used_car_dealer', 'tgt': 'used_car_dealer_occupation_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['employer_name', 'occupation_code', 'occupation_description', 'professional_registration_number', 'employer_details_narrative', 'primary_profession', 'used_car_dealer_occupation_indicator'] -%}
{%- set coalesce_rules = {
    'employer_name': ['t1', 't3'],
    'occupation_code': ['t3'],
    'occupation_description': ['t0', 't1', 't2', 't3'],
    'professional_registration_number': ['t1', 't3'],
    'employer_details_narrative': ['t1', 't3'],
    'primary_profession': ['t3'],
    'used_car_dealer_occupation_indicator': ['t3']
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
