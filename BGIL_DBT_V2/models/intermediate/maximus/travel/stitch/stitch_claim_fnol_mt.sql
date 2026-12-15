{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CLAIM_FNOL_MT (Maximus Travel), CLAIM grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__claim_fnol, the single source_model of sat_claim_fnol_mt.
{%- set sources = [
    {
        'model': 'stg_mt__clm_clmd',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'lossdesc', 'tgt': 'preliminary_loss_description', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'source_of_intimation', 'tgt': 'fnol_channel', 'cast': None},
            {'expr': 'claim_intimation_time', 'tgt': 'fnol_time', 'cast': None},
            {'expr': 'claim_circumstances', 'tgt': 'preliminary_loss_description', 'cast': None},
            {'expr': 'estimated_loss_amount', 'tgt': 'preliminary_loss_estimate', 'cast': None},
            {'expr': 'claim_intimator_mobile_number', 'tgt': 'reported_by_contact', 'cast': None},
            {'expr': 'claim_intimator_name', 'tgt': 'reported_by_name', 'cast': None},
            {'expr': 'portal_flag', 'tgt': 'self_service_indicator', 'cast': None},
            {'expr': 'are_you_claiming_for_add_on', 'tgt': 'add_on_claim_elected_indicator', 'cast': None},
            {'expr': 'name_of_person', 'tgt': 'claim_person_name', 'cast': None},
            {'expr': 'delay_reason_for_registration', 'tgt': 'delayed_intimation_reason', 'cast': None},
            {'expr': 'cause_of_claim', 'tgt': 'intimated_cause_of_claim', 'cast': None},
            {'expr': 'registration_flags', 'tgt': 'registration_flags', 'cast': None},
            {'expr': 'caller_email_id', 'tgt': 'reported_by_email', 'cast': None},
            {'expr': 'do_you_want_third_party_involvemnt', 'tgt': 'third_party_involvement_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['add_on_claim_elected_indicator', 'claim_person_name', 'delayed_intimation_reason', 'fnol_channel', 'fnol_time', 'intimated_cause_of_claim', 'preliminary_loss_description', 'preliminary_loss_estimate', 'registration_flags', 'reported_by_contact', 'reported_by_email', 'reported_by_name', 'self_service_indicator', 'third_party_involvement_indicator'] -%}
{%- set coalesce_rules = {
    'add_on_claim_elected_indicator': ['t1'],
    'claim_person_name': ['t1'],
    'delayed_intimation_reason': ['t1'],
    'fnol_channel': ['t1'],
    'fnol_time': ['t1'],
    'intimated_cause_of_claim': ['t1'],
    'preliminary_loss_description': ['t0', 't1'],
    'preliminary_loss_estimate': ['t1'],
    'registration_flags': ['t1'],
    'reported_by_contact': ['t1'],
    'reported_by_email': ['t1'],
    'reported_by_name': ['t1'],
    'self_service_indicator': ['t1'],
    'third_party_involvement_indicator': ['t1']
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
