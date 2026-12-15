{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CLAIM_HEADER_MT (Maximus Travel), CLAIM grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__claim_header, the single source_model of sat_claim_header_mt.
{%- set sources = [
    {
        'model': 'stg_mt__clm_clmd',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'claim_bucket', 'tgt': 'claim_category', 'cast': None},
            {'expr': 'subclaimno', 'tgt': 'claim_reference_number', 'cast': None},
            {'expr': 'claimstatus', 'tgt': 'claim_status', 'cast': None},
            {'expr': 'claimbranch', 'tgt': 'handling_org_unit_code', 'cast': None},
            {'expr': 'lossdate', 'tgt': 'loss_date', 'cast': 'timestamp_ntz'},
            {'expr': 'intimationdate', 'tgt': 'notification_date', 'cast': 'timestamp_ntz'},
            {'expr': 'primarycausecode', 'tgt': 'primary_cause_of_loss_code', 'cast': None},
            {'expr': 'primarycausedesc', 'tgt': 'primary_cause_of_loss_description', 'cast': None},
            {'expr': 'secondarycausecode', 'tgt': 'secondary_cause_of_loss_code', 'cast': None},
            {'expr': 'secondarycausedesc', 'tgt': 'secondary_cause_of_loss_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS'
    },
    {
        'model': 'resolved_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'intimation_date', 'tgt': 'notification_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'catastrophic_event_code', 'tgt': 'catastrophe_code', 'cast': None},
            {'expr': 'claim_types', 'tgt': 'claim_category', 'cast': None},
            {'expr': 'claim_owner', 'tgt': 'claim_handler_reference', 'cast': None},
            {'expr': 'claim_substatus', 'tgt': 'claim_sub_status', 'cast': None},
            {'expr': 'type_of_claim', 'tgt': 'claim_type', 'cast': None},
            {'expr': 'claim_handling_location_codemact_location_code', 'tgt': 'handling_org_unit_code', 'cast': None},
            {'expr': 'claim_reported_by', 'tgt': 'intimated_by_role', 'cast': None},
            {'expr': 'claim_intimation_type', 'tgt': 'intimation_channel', 'cast': None},
            {'expr': 'date_of_accident', 'tgt': 'loss_date', 'cast': 'timestamp_ntz'},
            {'expr': 'priority', 'tgt': 'priority_code', 'cast': None},
            {'expr': 'claim_registration_date', 'tgt': 'registration_date', 'cast': 'timestamp_ntz'},
            {'expr': 'add_on_covers', 'tgt': 'add_on_covers_claimed', 'cast': None},
            {'expr': 'coi_status', 'tgt': 'certificate_of_insurance_status', 'cast': None},
            {'expr': 'claim_close_reason', 'tgt': 'claim_close_reason', 'cast': None},
            {'expr': 'claim_location', 'tgt': 'claim_location_code', 'cast': None},
            {'expr': 'stateclaim', 'tgt': 'claim_state', 'cast': None},
            {'expr': 'clone_type', 'tgt': 'clone_type', 'cast': None},
            {'expr': 'ho_id', 'tgt': 'head_office_org_unit_code', 'cast': None},
            {'expr': 'claim_registration_location_', 'tgt': 'registration_org_unit_code', 'cast': None},
            {'expr': 'claim_registration_time', 'tgt': 'registration_time', 'cast': None},
            {'expr': 'claim_reopening_type', 'tgt': 'reopening_type', 'cast': None},
            {'expr': 'required_road_side_assistance', 'tgt': 'roadside_assistance_required_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmcov_msd_prop_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'intimation_date', 'tgt': 'notification_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't4',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'event_date', 'tgt': 'loss_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't5',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'loss_reason', 'tgt': 'loss_cause_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['catastrophe_code', 'claim_category', 'claim_handler_reference', 'claim_reference_number', 'claim_status', 'claim_sub_status', 'claim_type', 'handling_org_unit_code', 'intimated_by_role', 'intimation_channel', 'loss_date', 'notification_date', 'priority_code', 'registration_date', 'add_on_covers_claimed', 'certificate_of_insurance_status', 'claim_close_reason', 'claim_location_code', 'claim_state', 'clone_type', 'head_office_org_unit_code', 'loss_cause_description', 'primary_cause_of_loss_code', 'primary_cause_of_loss_description', 'registration_org_unit_code', 'registration_time', 'reopening_type', 'roadside_assistance_required_indicator', 'secondary_cause_of_loss_code', 'secondary_cause_of_loss_description'] -%}
{%- set coalesce_rules = {
    'catastrophe_code': ['t2'],
    'claim_category': ['t0', 't2'],
    'claim_handler_reference': ['t2'],
    'claim_reference_number': ['t0'],
    'claim_status': ['t0'],
    'claim_sub_status': ['t2'],
    'claim_type': ['t2'],
    'handling_org_unit_code': ['t0', 't2'],
    'intimated_by_role': ['t2'],
    'intimation_channel': ['t2'],
    'loss_date': ['t0', 't2', 't4'],
    'notification_date': ['t0', 't1', 't3'],
    'priority_code': ['t2'],
    'registration_date': ['t2'],
    'add_on_covers_claimed': ['t2'],
    'certificate_of_insurance_status': ['t2'],
    'claim_close_reason': ['t2'],
    'claim_location_code': ['t2'],
    'claim_state': ['t2'],
    'clone_type': ['t2'],
    'head_office_org_unit_code': ['t2'],
    'loss_cause_description': ['t5'],
    'primary_cause_of_loss_code': ['t0'],
    'primary_cause_of_loss_description': ['t0'],
    'registration_org_unit_code': ['t2'],
    'registration_time': ['t2'],
    'reopening_type': ['t2'],
    'roadside_assistance_required_indicator': ['t2'],
    'secondary_cause_of_loss_code': ['t0'],
    'secondary_cause_of_loss_description': ['t0']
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
