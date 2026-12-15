{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_RISK_TRAVEL_TRIP_ITINERARY_MT (Maximus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__aug_risk_travel_trip_itinerary, the single source_model of sat_aug_risk_travel_trip_itinerary_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'arrival_date', 'tgt': 'arrival_date', 'cast': 'timestamp_ntz'},
            {'expr': 'arrival_time', 'tgt': 'arrival_time', 'cast': None},
            {'expr': 'departure_airport_code', 'tgt': 'departure_airport_code', 'cast': None},
            {'expr': 'departure_country', 'tgt': 'departure_country', 'cast': None},
            {'expr': 'departure_time', 'tgt': 'departure_time', 'cast': None},
            {'expr': 'flight_no', 'tgt': 'flight_number', 'cast': None},
            {'expr': 'onward_return', 'tgt': 'onward_or_return_indicator', 'cast': None},
            {'expr': 'pnr', 'tgt': 'pnr_number', 'cast': None},
            {'expr': 'travel_date', 'tgt': 'travel_date', 'cast': 'timestamp_ntz'},
            {'expr': 'trip_no', 'tgt': 'trip_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || nullif(trim(w0_policy_quote_number), '') || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'arrival_date', 'tgt': 'arrival_date', 'cast': 'timestamp_ntz'},
            {'expr': 'arrival_time', 'tgt': 'arrival_time', 'cast': None},
            {'expr': 'departure_airport_code', 'tgt': 'departure_airport_code', 'cast': None},
            {'expr': 'departure_country', 'tgt': 'departure_country', 'cast': None},
            {'expr': 'departure_time', 'tgt': 'departure_time', 'cast': None},
            {'expr': 'flight_no', 'tgt': 'flight_number', 'cast': None},
            {'expr': 'onward_return', 'tgt': 'onward_or_return_indicator', 'cast': None},
            {'expr': 'pnr', 'tgt': 'pnr_number', 'cast': None},
            {'expr': 'travel_date', 'tgt': 'travel_date', 'cast': 'timestamp_ntz'},
            {'expr': 'trip_no', 'tgt': 'trip_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['arrival_date', 'arrival_time', 'departure_airport_code', 'departure_country', 'departure_time', 'flight_number', 'onward_or_return_indicator', 'pnr_number', 'travel_date', 'trip_number'] -%}
{%- set coalesce_rules = {
    'arrival_date': ['t0', 't1'],
    'arrival_time': ['t0', 't1'],
    'departure_airport_code': ['t0', 't1'],
    'departure_country': ['t0', 't1'],
    'departure_time': ['t0', 't1'],
    'flight_number': ['t0', 't1'],
    'onward_or_return_indicator': ['t0', 't1'],
    'pnr_number': ['t0', 't1'],
    'travel_date': ['t0', 't1'],
    'trip_number': ['t0', 't1']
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
