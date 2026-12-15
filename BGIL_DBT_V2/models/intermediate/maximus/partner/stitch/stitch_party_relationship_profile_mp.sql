{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_RELATIONSHIP_PROFILE_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_relationship_profile, the single source_model of sat_party_relationship_profile_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'referral_by', 'tgt': 'referredbyreference', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'relationship_with_employee', 'tgt': 'employeerelationshipdetail', 'cast': None},
            {'expr': 'are_you_an_existing_bajaj_allianz_customer', 'tgt': 'existingcustomerindicator', 'cast': None},
            {'expr': 'provide_a_declaration_to_confirm_that_the_service_provider_relationship_with_any_bajaj_group', 'tgt': 'groupcompanyrelationshipdeclaration', 'cast': None},
            {'expr': 'relationship_with_hni', 'tgt': 'hnirelationshipdetail', 'cast': None},
            {'expr': 'relationship_with_prive', 'tgt': 'priverelationshipdetail', 'cast': None},
            {'expr': 'reference_code', 'tgt': 'referencecode', 'cast': None},
            {'expr': 'reference', 'tgt': 'referencename', 'cast': None},
            {'expr': 'any_relation_with_bajaj_group', 'tgt': 'relatedtoinsurergroupindicator', 'cast': None},
            {'expr': 'name_of_the_zonal_or_national_manager', 'tgt': 'relationshipownermanagername', 'cast': None},
            {'expr': 'transacts_business_with_other_bagic_office_also', 'tgt': 'transactswithotherofficeindicator', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['referredbyreference', 'employeerelationshipdetail', 'existingcustomerindicator', 'groupcompanyrelationshipdeclaration', 'hnirelationshipdetail', 'priverelationshipdetail', 'referencecode', 'referencename', 'relatedtoinsurergroupindicator', 'relationshipownermanagername', 'transactswithotherofficeindicator'] -%}
{%- set coalesce_rules = {
    'referredbyreference': ['t0'],
    'employeerelationshipdetail': ['t1'],
    'existingcustomerindicator': ['t1'],
    'groupcompanyrelationshipdeclaration': ['t1'],
    'hnirelationshipdetail': ['t1'],
    'priverelationshipdetail': ['t1'],
    'referencecode': ['t1'],
    'referencename': ['t1'],
    'relatedtoinsurergroupindicator': ['t1'],
    'relationshipownermanagername': ['t1'],
    'transactswithotherofficeindicator': ['t1']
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
