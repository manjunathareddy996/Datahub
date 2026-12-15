{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_ORGANISATION_PROFILE_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_organisation_profile, the single source_model of sat_party_organisation_profile_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'registration_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': 'registration_date', 'tgt': 'date_of_incorporation', 'cast': 'timestamp_ntz'},
            {'expr': 'type_of_organization', 'tgt': 'legal_constitution_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'annual_turnover', 'tgt': 'annual_turnover', 'cast': None},
            {'expr': 'company_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': 'industry_code', 'tgt': 'industry_code', 'cast': None},
            {'expr': 'constitution_of_business', 'tgt': 'legal_constitution_type', 'cast': None},
            {'expr': 'msme_classification', 'tgt': 'msme_category', 'cast': None},
            {'expr': 'msme_applicable', 'tgt': 'msme_indicator', 'cast': None},
            {'expr': 'paid_up_capital', 'tgt': 'paid_up_capital', 'cast': None},
            {'expr': 'coalesce(global_co_name, parent_co)', 'tgt': 'parent_entity_name', 'cast': None},
            {'expr': 'date_of_registration', 'tgt': 'business_registration_date', 'cast': 'timestamp_ntz'},
            {'expr': 'business_type', 'tgt': 'business_type_code', 'cast': None},
            {'expr': 'infrastructure_subsector', 'tgt': 'infrastructure_sub_sector', 'cast': None},
            {'expr': 'is_the_organisation_a_registered_business_trust', 'tgt': 'registered_business_trust_indicator', 'cast': None},
            {'expr': 'are_you_registered_company', 'tgt': 'registered_company_declared_indicator', 'cast': None},
            {'expr': 'trade_name', 'tgt': 'trade_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(party_code),'') is not null then nullif(trim(party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'registration_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': 'registration_date', 'tgt': 'date_of_incorporation', 'cast': 'timestamp_ntz'},
            {'expr': 'type_of_organization', 'tgt': 'legal_constitution_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'annual_turnover', 'tgt': 'annual_turnover', 'cast': None},
            {'expr': 'company_no', 'tgt': 'business_registration_number', 'cast': None},
            {'expr': 'date_of_registration_or_incorporation', 'tgt': 'date_of_incorporation', 'cast': 'timestamp_ntz'},
            {'expr': 'coalesce(client_industry_type, industry_code)', 'tgt': 'industry_code', 'cast': None},
            {'expr': 'constitution_of_business', 'tgt': 'legal_constitution_type', 'cast': None},
            {'expr': 'msme_classification', 'tgt': 'msme_category', 'cast': None},
            {'expr': 'msme_applicable', 'tgt': 'msme_indicator', 'cast': None},
            {'expr': 'business_details', 'tgt': 'nature_of_business', 'cast': None},
            {'expr': 'sector_selection', 'tgt': 'nic_code', 'cast': None},
            {'expr': 'paid_up_capital', 'tgt': 'paid_up_capital', 'cast': None},
            {'expr': 'coalesce(global_co_name, parent_co)', 'tgt': 'parent_entity_name', 'cast': None},
            {'expr': 'date_of_registration', 'tgt': 'business_registration_date', 'cast': 'timestamp_ntz'},
            {'expr': 'business_type', 'tgt': 'business_type_code', 'cast': None},
            {'expr': 'infrastructure_subsector', 'tgt': 'infrastructure_sub_sector', 'cast': None},
            {'expr': 'other_client_industry_type', 'tgt': 'other_industry_type_description', 'cast': None},
            {'expr': 'is_the_organisation_a_registered_business_trust', 'tgt': 'registered_business_trust_indicator', 'cast': None},
            {'expr': 'are_you_registered_company', 'tgt': 'registered_company_declared_indicator', 'cast': None},
            {'expr': 'trade_name', 'tgt': 'trade_name', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['annual_turnover', 'business_registration_date', 'business_registration_number', 'business_type_code', 'date_of_incorporation', 'industry_code', 'infrastructure_sub_sector', 'legal_constitution_type', 'msme_category', 'msme_indicator', 'nature_of_business', 'nic_code', 'other_industry_type_description', 'paid_up_capital', 'parent_entity_name', 'registered_business_trust_indicator', 'registered_company_declared_indicator', 'trade_name'] -%}
{%- set coalesce_rules = {
    'annual_turnover': ['t1', 't3'],
    'business_registration_date': ['t1', 't3'],
    'business_registration_number': ['t0', 't1', 't2', 't3'],
    'business_type_code': ['t1', 't3'],
    'date_of_incorporation': ['t0', 't2', 't3'],
    'industry_code': ['t1', 't3'],
    'infrastructure_sub_sector': ['t1', 't3'],
    'legal_constitution_type': ['t0', 't1', 't2', 't3'],
    'msme_category': ['t1', 't3'],
    'msme_indicator': ['t1', 't3'],
    'nature_of_business': ['t3'],
    'nic_code': ['t3'],
    'other_industry_type_description': ['t3'],
    'paid_up_capital': ['t1', 't3'],
    'parent_entity_name': ['t1', 't3'],
    'registered_business_trust_indicator': ['t1', 't3'],
    'registered_company_declared_indicator': ['t1', 't3'],
    'trade_name': ['t1', 't3']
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
