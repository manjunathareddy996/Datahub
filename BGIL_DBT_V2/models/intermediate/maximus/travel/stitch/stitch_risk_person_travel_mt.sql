{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_TRAVEL_MT (Maximus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__risk_person_travel, the single source_model of sat_risk_person_travel_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_cov_covp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'trip_durationace', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'trip_typeace_domestic', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'trip_coverage', 'tgt': 'trip_coverage_basis', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_COVER_DETAILS_COVER_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_msp_msd_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'arrival_country', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'geographical_coverage', 'tgt': 'geographical_zone', 'cast': None},
            {'expr': 'trip_duration_in_days', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'return_date', 'tgt': 'trip_end_date', 'cast': 'timestamp_ntz'},
            {'expr': 'departure_date', 'tgt': 'trip_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'trip_type_tripcal', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'trip_type_incov', 'tgt': 'cover_trip_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'place_of_destination', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'total_trip_duration_in_days', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'coalesce(trip_typeace, journey_typeace)', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'flight_details', 'tgt': 'flight_itinerary_detail', 'cast': None},
            {'expr': 'guided_tours', 'tgt': 'guided_tour_indicator', 'cast': None},
            {'expr': 'total_stay_overseas_in_days', 'tgt': 'overseas_stay_days', 'cast': None},
            {'expr': 'plan_name', 'tgt': 'plan_name', 'cast': None},
            {'expr': 'priority_member', 'tgt': 'priority_member_indicator', 'cast': None},
            {'expr': 'risk_expiry_date', 'tgt': 'risk_cover_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'risk_inception_date', 'tgt': 'risk_cover_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'risk_plan', 'tgt': 'risk_plan_code', 'cast': None},
            {'expr': 'standard_risk_ace', 'tgt': 'standard_risk_indicator', 'cast': None},
            {'expr': 'trip_details', 'tgt': 'trip_description', 'cast': None},
            {'expr': 'place_of_origin', 'tgt': 'trip_origin_place', 'cast': None},
            {'expr': 'uhc_code', 'tgt': 'uhc_code', 'cast': None},
            {'expr': 'visa_application_number', 'tgt': 'visa_application_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_msp_msd_prop_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(pnr),''), nullif(trim(trip_no),'')) is not null then 'TRIP:' || coalesce(nullif(trim(pnr), ''), nullif(trim(trip_no), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'destination_country', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'geographical_coverage', 'tgt': 'geographical_zone', 'cast': None},
            {'expr': 'departure_date', 'tgt': 'trip_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'arrival_country', 'tgt': 'arrival_country', 'cast': None},
            {'expr': 'arrival_date', 'tgt': 'arrival_date', 'cast': 'timestamp_ntz'},
            {'expr': 'arrival_time', 'tgt': 'arrival_time', 'cast': None},
            {'expr': 'departure_airport_code', 'tgt': 'departure_airport_code', 'cast': None},
            {'expr': 'departure_country', 'tgt': 'departure_country', 'cast': None},
            {'expr': 'departure_time', 'tgt': 'departure_time', 'cast': None},
            {'expr': 'destination_continent', 'tgt': 'destination_continent', 'cast': None},
            {'expr': 'flight_no', 'tgt': 'flight_number', 'cast': None},
            {'expr': 'duration_type', 'tgt': 'trip_duration_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_msp_imsd_inp_pv',
        'alias': 't4',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'arrival_country', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'geographical_coverage', 'tgt': 'geographical_zone', 'cast': None},
            {'expr': 'trip_duration_in_days', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'return_date', 'tgt': 'trip_end_date', 'cast': 'timestamp_ntz'},
            {'expr': 'departure_date', 'tgt': 'trip_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'trip_type_tripcal', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'trip_type_incov', 'tgt': 'cover_trip_type', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_MULTI_SET_PROPERTY_INPUT_MULTI_SET_DETAIL_INPUT_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskc_rskc_prop_rl_pv',
        'alias': 't5',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'trip_durationace', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'trip_typeace_domestic', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'trip_coverage', 'tgt': 'trip_coverage_basis', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_COVER_RISK_COVER_PROPERTY_RULE_LIST_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't6',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_quote_number), ''), '') || '#' || coalesce(nullif(trim(w1_pol_risk_id), ''), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'place_of_destination', 'tgt': 'destination_country', 'cast': None},
            {'expr': 'total_trip_duration_in_days', 'tgt': 'trip_duration', 'cast': None},
            {'expr': 'coalesce(trip_typeace, journey_typeace)', 'tgt': 'trip_type', 'cast': None},
            {'expr': 'flight_details', 'tgt': 'flight_itinerary_detail', 'cast': None},
            {'expr': 'guided_tours', 'tgt': 'guided_tour_indicator', 'cast': None},
            {'expr': 'total_stay_overseas_in_days', 'tgt': 'overseas_stay_days', 'cast': None},
            {'expr': 'plan_name', 'tgt': 'plan_name', 'cast': None},
            {'expr': 'priority_member', 'tgt': 'priority_member_indicator', 'cast': None},
            {'expr': 'risk_expiry_date', 'tgt': 'risk_cover_expiry_date', 'cast': 'timestamp_ntz'},
            {'expr': 'risk_inception_date', 'tgt': 'risk_cover_inception_date', 'cast': 'timestamp_ntz'},
            {'expr': 'risk_plan', 'tgt': 'risk_plan_code', 'cast': None},
            {'expr': 'standard_risk_ace', 'tgt': 'standard_risk_indicator', 'cast': None},
            {'expr': 'trip_details', 'tgt': 'trip_description', 'cast': None},
            {'expr': 'place_of_origin', 'tgt': 'trip_origin_place', 'cast': None},
            {'expr': 'uhc_code', 'tgt': 'uhc_code', 'cast': None},
            {'expr': 'visa_application_number', 'tgt': 'visa_application_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['destination_country', 'geographical_zone', 'trip_duration', 'trip_end_date', 'trip_start_date', 'trip_type', 'arrival_country', 'arrival_date', 'arrival_time', 'cover_trip_type', 'departure_airport_code', 'departure_country', 'departure_time', 'destination_continent', 'flight_itinerary_detail', 'flight_number', 'guided_tour_indicator', 'overseas_stay_days', 'plan_name', 'priority_member_indicator', 'risk_cover_expiry_date', 'risk_cover_inception_date', 'risk_plan_code', 'standard_risk_indicator', 'trip_coverage_basis', 'trip_description', 'trip_duration_type', 'trip_origin_place', 'uhc_code', 'visa_application_number'] -%}
{%- set coalesce_rules = {
    'destination_country': ['t1', 't2', 't3', 't4', 't6'],
    'geographical_zone': ['t1', 't3', 't4'],
    'trip_duration': ['t0', 't1', 't2', 't4', 't5', 't6'],
    'trip_end_date': ['t1', 't4'],
    'trip_start_date': ['t1', 't3', 't4'],
    'trip_type': ['t0', 't1', 't2', 't4', 't5', 't6'],
    'arrival_country': ['t3'],
    'arrival_date': ['t3'],
    'arrival_time': ['t3'],
    'cover_trip_type': ['t1', 't4'],
    'departure_airport_code': ['t3'],
    'departure_country': ['t3'],
    'departure_time': ['t3'],
    'destination_continent': ['t3'],
    'flight_itinerary_detail': ['t2', 't6'],
    'flight_number': ['t3'],
    'guided_tour_indicator': ['t2', 't6'],
    'overseas_stay_days': ['t2', 't6'],
    'plan_name': ['t2', 't6'],
    'priority_member_indicator': ['t2', 't6'],
    'risk_cover_expiry_date': ['t2', 't6'],
    'risk_cover_inception_date': ['t2', 't6'],
    'risk_plan_code': ['t2', 't6'],
    'standard_risk_indicator': ['t2', 't6'],
    'trip_coverage_basis': ['t0', 't5'],
    'trip_description': ['t2', 't6'],
    'trip_duration_type': ['t3'],
    'trip_origin_place': ['t2', 't6'],
    'uhc_code': ['t2', 't6'],
    'visa_application_number': ['t2', 't6']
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
    qualify row_number() over (partition by parent_bk order by ldts desc) = 1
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
