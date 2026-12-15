{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CLAIM_TRAVEL_DETAIL_MT (Maximus Travel), CLAIM grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__claim_travel_detail, the single source_model of sat_claim_travel_detail_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'country_of_loss', 'tgt': 'country_of_incident', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'type_of_loss', 'tgt': 'claim_sub_type', 'cast': None},
            {'expr': 'country_of_loss', 'tgt': 'country_of_incident', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'type', 'tgt': 'claim_sub_type', 'cast': None},
            {'expr': 'country_of_loss', 'tgt': 'country_of_incident', 'cast': None},
            {'expr': 'loss_amount_currency', 'tgt': 'currency_of_loss', 'cast': None},
            {'expr': 'date_of_incident', 'tgt': 'incident_date', 'cast': 'timestamp_ntz'},
            {'expr': 'loss_amount', 'tgt': 'loss_amount_foreign', 'cast': None},
            {'expr': 'loss_amount_in_inr', 'tgt': 'loss_amount_inr', 'cast': None},
            {'expr': 'accidental', 'tgt': 'accidental_indicator', 'cast': None},
            {'expr': 'pcs_descreption', 'tgt': 'affected_items_description', 'cast': None},
            {'expr': 'baggage_delivery_date', 'tgt': 'baggage_delivery_date', 'cast': 'timestamp_ntz'},
            {'expr': 'baggage_delivery_time', 'tgt': 'baggage_delivery_time', 'cast': None},
            {'expr': 'total_duration', 'tgt': 'claimed_event_duration', 'cast': None},
            {'expr': 'pertinent_person_insuredspousechildren', 'tgt': 'claim_line_insured_person_relationship', 'cast': None},
            {'expr': 'description_of_incident', 'tgt': 'incident_description', 'cast': None},
            {'expr': 'time_of_incident', 'tgt': 'incident_time', 'cast': None},
            {'expr': 'number_of_bags', 'tgt': 'number_of_bags_affected', 'cast': None},
            {'expr': 'purpose_of_visit', 'tgt': 'purpose_of_visit', 'cast': None},
            {'expr': 'date_of_release', 'tgt': 'release_date', 'cast': 'timestamp_ntz'},
            {'expr': 'time_of_release', 'tgt': 'release_time', 'cast': None},
            {'expr': 'trip_end_country', 'tgt': 'trip_destination_country', 'cast': None},
            {'expr': 'weather_condition', 'tgt': 'weather_condition_at_incident', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'stg_mt__clm_clmd',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'no_of_days_availed_conv', 'tgt': 'benefit_days_availed', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS'
    }
] -%}
{%- set output_columns = ['claim_sub_type', 'country_of_incident', 'currency_of_loss', 'incident_date', 'loss_amount_foreign', 'loss_amount_inr', 'accidental_indicator', 'affected_items_description', 'baggage_delivery_date', 'baggage_delivery_time', 'benefit_days_availed', 'claimed_event_duration', 'claim_line_insured_person_relationship', 'incident_description', 'incident_time', 'number_of_bags_affected', 'purpose_of_visit', 'release_date', 'release_time', 'trip_destination_country', 'weather_condition_at_incident'] -%}
{%- set coalesce_rules = {
    'claim_sub_type': ['t1', 't2'],
    'country_of_incident': ['t0', 't1', 't2'],
    'currency_of_loss': ['t2'],
    'incident_date': ['t2'],
    'loss_amount_foreign': ['t2'],
    'loss_amount_inr': ['t2'],
    'accidental_indicator': ['t2'],
    'affected_items_description': ['t2'],
    'baggage_delivery_date': ['t2'],
    'baggage_delivery_time': ['t2'],
    'benefit_days_availed': ['t3'],
    'claimed_event_duration': ['t2'],
    'claim_line_insured_person_relationship': ['t2'],
    'incident_description': ['t2'],
    'incident_time': ['t2'],
    'number_of_bags_affected': ['t2'],
    'purpose_of_visit': ['t2'],
    'release_date': ['t2'],
    'release_time': ['t2'],
    'trip_destination_country': ['t2'],
    'weather_condition_at_incident': ['t2']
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
