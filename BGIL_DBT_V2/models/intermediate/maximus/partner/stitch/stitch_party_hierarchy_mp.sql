{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_HIERARCHY_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_hierarchy, the single source_model of sat_party_hierarchy_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd',
        'alias': 't0',
        'key_expr': 'party_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'parent_party_code', 'tgt': 'reporting_parent_reference', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'level', 'tgt': 'hierarchy_level', 'cast': None},
            {'expr': 'parent_party_code', 'tgt': 'reporting_parent_reference', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't2',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'bm_username', 'tgt': 'branchmanageruseridentifier', 'cast': None},
            {'expr': 'distribution', 'tgt': 'distributionclassification', 'cast': None},
            {'expr': 'dstr', 'tgt': 'distributorcode', 'cast': None},
            {'expr': 'ra_ecode', 'tgt': 'relationship_associate_employee_code', 'cast': None},
            {'expr': 'selling_dealer', 'tgt': 'sellingdealerreference', 'cast': None},
            {'expr': 'servicing_agent', 'tgt': 'servicingagentreference', 'cast': None},
            {'expr': 'technical_section', 'tgt': 'technicalsectioncode', 'cast': None},
            {'expr': 'transfer_case', 'tgt': 'transfercaseindicator', 'cast': None},
            {'expr': 'transfer', 'tgt': 'transfer_indicator', 'cast': None},
            {'expr': 'zone', 'tgt': 'zonecode', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['hierarchy_level', 'reporting_parent_reference', 'branchmanageruseridentifier', 'distributionclassification', 'distributorcode', 'relationship_associate_employee_code', 'sellingdealerreference', 'servicingagentreference', 'technicalsectioncode', 'transfercaseindicator', 'transfer_indicator', 'zonecode'] -%}
{%- set coalesce_rules = {
    'hierarchy_level': ['t1'],
    'reporting_parent_reference': ['t0', 't1'],
    'branchmanageruseridentifier': ['t2'],
    'distributionclassification': ['t2'],
    'distributorcode': ['t2'],
    'relationship_associate_employee_code': ['t2'],
    'sellingdealerreference': ['t2'],
    'servicingagentreference': ['t2'],
    'technicalsectioncode': ['t2'],
    'transfercaseindicator': ['t2'],
    'transfer_indicator': ['t2'],
    'zonecode': ['t2']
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
