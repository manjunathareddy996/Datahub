{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_GEO_MP (Maximus Partner), LOCATION grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__common_geo, the single source_model of sat_common_geo_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_party_addr_prop_pv',
        'alias': 't0',
        'key_expr': "case when coalesce(upper(trim(to_varchar(land_mark))), upper(trim(to_varchar(area))), upper(trim(to_varchar(post_office))), upper(trim(to_varchar(city))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(land_mark))), ''), coalesce(upper(trim(to_varchar(area))), ''), coalesce(upper(trim(to_varchar(post_office))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''))) end",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'geo_coordinate_latitude', 'tgt': 'latitude', 'cast': None},
            {'expr': 'geo_coordinate_longitude', 'tgt': 'longitude', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': "case when coalesce(upper(trim(to_varchar(our_office_address))), upper(trim(to_varchar(current_permanent_overseas_address_line_2))), upper(trim(to_varchar(current_permanent_overseas_address_line_3))), upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), upper(trim(to_varchar(correspondence_local_address_district))), upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), upper(trim(to_varchar(local_address_pin_code))), upper(trim(to_varchar(current_permanent_overseas_address_country)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(our_office_address))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_2))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_line_3))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_city_town_village))), ''), coalesce(upper(trim(to_varchar(correspondence_local_address_district))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_state_ut))), ''), coalesce(upper(trim(to_varchar(local_address_pin_code))), ''), coalesce(upper(trim(to_varchar(current_permanent_overseas_address_country))), ''))) end",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'latitude', 'tgt': 'latitude', 'cast': None},
            {'expr': 'longitude', 'tgt': 'longitude', 'cast': None},
            {'expr': 'region', 'tgt': 'region_code', 'cast': None},
            {'expr': 'area', 'tgt': 'region_name', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_party_addr_prop_pv',
        'alias': 't2',
        'key_expr': "case when coalesce(upper(trim(to_varchar(land_mark))), upper(trim(to_varchar(area))), upper(trim(to_varchar(post_office))), upper(trim(to_varchar(city))), upper(trim(to_varchar(state))), upper(trim(to_varchar(pincode)))) is null then null else md5(concat_ws('|', coalesce(upper(trim(to_varchar(land_mark))), ''), coalesce(upper(trim(to_varchar(area))), ''), coalesce(upper(trim(to_varchar(post_office))), ''), coalesce(upper(trim(to_varchar(city))), ''), coalesce(upper(trim(to_varchar(state))), ''), coalesce(upper(trim(to_varchar(pincode))), ''))) end",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'geo_coordinate_altitude', 'tgt': 'altitude', 'cast': None}
        ],
        'source_tag': 'pd_party_addr_prop_pv'
    }
] -%}
{%- set output_columns = ['latitude', 'longitude', 'region_code', 'region_name', 'altitude'] -%}
{%- set coalesce_rules = {
    'latitude': ['t0', 't1'],
    'longitude': ['t0', 't1'],
    'region_code': ['t1'],
    'region_name': ['t1'],
    'altitude': ['t2']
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
