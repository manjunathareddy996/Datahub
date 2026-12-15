{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for COMMON_GEO_MT (Maximus Travel), LOCATION grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__common_geo, the single source_model of sat_common_geo_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pa_address_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(area),''), nullif(trim(land_mark),''), nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(area), ''), '') || '#' || coalesce(nullif(trim(land_mark), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pincode), ''), '')), '####')), '[[:space:]]+', ' '))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'geo_coordinate_altitude', 'tgt': 'altitude', 'cast': None},
            {'expr': 'geo_coordinate_latitude', 'tgt': 'latitude', 'cast': None},
            {'expr': 'geo_coordinate_longitude', 'tgt': 'longitude', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_off_oa_address_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_address1),''), nullif(trim(w1_address2),''), nullif(trim(w2_address3),''), nullif(trim(w3_city),''), nullif(trim(w4_state),''), nullif(trim(w5_pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(w0_address1), ''), '') || '#' || coalesce(nullif(trim(w1_address2), ''), '') || '#' || coalesce(nullif(trim(w2_address3), ''), '') || '#' || coalesce(nullif(trim(w3_city), ''), '') || '#' || coalesce(nullif(trim(w4_state), ''), '') || '#' || coalesce(nullif(trim(w5_pincode), ''), '')), '#####')), '[[:space:]]+', ' '))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'geo_coordinate_altitude', 'tgt': 'altitude', 'cast': None},
            {'expr': 'geo_coordinate_latitude', 'tgt': 'latitude', 'cast': None},
            {'expr': 'geo_coordinate_longitude', 'tgt': 'longitude', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_OFFICE_DETAILS_OFFICE_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_prp_pa_address_prop_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(area),''), nullif(trim(land_mark),''), nullif(trim(city),''), nullif(trim(state),''), nullif(trim(pincode),'')) is not null then md5(upper(regexp_replace(trim(nullif(trim(coalesce(nullif(trim(area), ''), '') || '#' || coalesce(nullif(trim(land_mark), ''), '') || '#' || coalesce(nullif(trim(city), ''), '') || '#' || coalesce(nullif(trim(state), ''), '') || '#' || coalesce(nullif(trim(pincode), ''), '')), '####')), '[[:space:]]+', ' '))) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'geo_coordinate_altitude', 'tgt': 'altitude', 'cast': None},
            {'expr': 'geo_coordinate_latitude', 'tgt': 'latitude', 'cast': None},
            {'expr': 'geo_coordinate_longitude', 'tgt': 'longitude', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_ADDRESS_ADDRESS_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['altitude', 'latitude', 'longitude'] -%}
{%- set coalesce_rules = {
    'altitude': ['t0', 't1', 't2'],
    'latitude': ['t0', 't1', 't2'],
    'longitude': ['t0', 't1', 't2']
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
