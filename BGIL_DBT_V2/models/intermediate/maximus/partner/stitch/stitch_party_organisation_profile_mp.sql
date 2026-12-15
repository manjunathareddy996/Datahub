{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_ORGANISATION_PROFILE_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_organisation_profile, the single source_model of sat_party_organisation_profile_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd',
        'alias': 't0',
        'key_expr': 'party_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'registration_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': '(registration_date)::timestamp_ntz', 'tgt': 'date_of_incorporation', 'cast': None},
            {'expr': 'type_of_organization', 'tgt': 'legal_constitution_type', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'annual_turnover', 'tgt': 'annual_turnover', 'cast': None},
            {'expr': 'company_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': '(date_of_registration_or_incorporation)::timestamp_ntz', 'tgt': 'date_of_incorporation', 'cast': None},
            {'expr': 'global_co_name', 'tgt': 'group_name', 'cast': None},
            {'expr': 'industry_code', 'tgt': 'industry_code', 'cast': None},
            {'expr': 'industry_type', 'tgt': 'industry_description', 'cast': None},
            {'expr': 'legal_constitution', 'tgt': 'legal_constitution_type', 'cast': None},
            {'expr': 'msme_classification', 'tgt': 'msme_category', 'cast': None},
            {'expr': 'msme_applicable', 'tgt': 'msme_indicator', 'cast': None},
            {'expr': 'business_type', 'tgt': 'nature_of_business', 'cast': None},
            {'expr': 'staff_strength_total', 'tgt': 'numberofemployees', 'cast': None},
            {'expr': 'paid_up_capital', 'tgt': 'paid_up_capital', 'cast': None},
            {'expr': 'parent_co', 'tgt': 'parent_entity_name', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't2',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'alternate_location_details', 'tgt': 'alternatelocationdetails', 'cast': None},
            {'expr': 'business_details', 'tgt': 'business_description', 'cast': None},
            {'expr': 'sector_selection', 'tgt': 'businesssectorcode', 'cast': None},
            {'expr': 'client_geography', 'tgt': 'clientgeography', 'cast': None},
            {'expr': 'address_of_the_coordinating_office', 'tgt': 'coordinatingofficeaddress', 'cast': None},
            {'expr': 'credit_limit_cin_no', 'tgt': 'creditlimitcinnumber', 'cast': None},
            {'expr': 'staff_strength_for_bagic', 'tgt': 'dedicatedstaffcountforinsurer', 'cast': None},
            {'expr': 'team_leader_for_bagic', 'tgt': 'dedicatedteamleadercountforinsurer', 'cast': None},
            {'expr': 'type_of_government', 'tgt': 'governmentbodytype', 'cast': None},
            {'expr': 'infrastructure_subsector', 'tgt': 'infrastructure_sub_sector', 'cast': None},
            {'expr': 'other_entities', 'tgt': 'otherrelatedentities', 'cast': None},
            {'expr': 'ownership', 'tgt': 'ownershiptype', 'cast': None},
            {'expr': 'is_the_organisation_a_registered_business_trust', 'tgt': 'registered_business_trust_indicator', 'cast': None},
            {'expr': 'are_you_registered_company', 'tgt': 'registered_company_indicator', 'cast': None},
            {'expr': 'business_company', 'tgt': 'represented_business_name', 'cast': None},
            {'expr': 'team_leader_total', 'tgt': 'totalteamleadercount', 'cast': None},
            {'expr': 'total_team_strength', 'tgt': 'totalteamstrength', 'cast': None},
            {'expr': 'year_of_establishment_of_contractors_firm', 'tgt': 'yearofestablishment', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['annual_turnover', 'business_registration_number', 'date_of_incorporation', 'group_name', 'industry_code', 'industry_description', 'legal_constitution_type', 'msme_category', 'msme_indicator', 'nature_of_business', 'numberofemployees', 'paid_up_capital', 'parent_entity_name', 'alternatelocationdetails', 'business_description', 'businesssectorcode', 'clientgeography', 'coordinatingofficeaddress', 'creditlimitcinnumber', 'dedicatedstaffcountforinsurer', 'dedicatedteamleadercountforinsurer', 'governmentbodytype', 'infrastructure_sub_sector', 'otherrelatedentities', 'ownershiptype', 'registered_business_trust_indicator', 'registered_company_indicator', 'represented_business_name', 'totalteamleadercount', 'totalteamstrength', 'yearofestablishment'] -%}
{%- set coalesce_rules = {
    'annual_turnover': ['t1'],
    'business_registration_number': ['t0', 't1'],
    'date_of_incorporation': ['t0', 't1'],
    'group_name': ['t1'],
    'industry_code': ['t1'],
    'industry_description': ['t1'],
    'legal_constitution_type': ['t0', 't1'],
    'msme_category': ['t1'],
    'msme_indicator': ['t1'],
    'nature_of_business': ['t1'],
    'numberofemployees': ['t1'],
    'paid_up_capital': ['t1'],
    'parent_entity_name': ['t1'],
    'alternatelocationdetails': ['t2'],
    'business_description': ['t2'],
    'businesssectorcode': ['t2'],
    'clientgeography': ['t2'],
    'coordinatingofficeaddress': ['t2'],
    'creditlimitcinnumber': ['t2'],
    'dedicatedstaffcountforinsurer': ['t2'],
    'dedicatedteamleadercountforinsurer': ['t2'],
    'governmentbodytype': ['t2'],
    'infrastructure_sub_sector': ['t2'],
    'otherrelatedentities': ['t2'],
    'ownershiptype': ['t2'],
    'registered_business_trust_indicator': ['t2'],
    'registered_company_indicator': ['t2'],
    'represented_business_name': ['t2'],
    'totalteamleadercount': ['t2'],
    'totalteamstrength': ['t2'],
    'yearofestablishment': ['t2']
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
