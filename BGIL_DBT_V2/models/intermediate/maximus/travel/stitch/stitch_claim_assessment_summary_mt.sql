{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CLAIM_ASSESSMENT_SUMMARY_MT (Maximus Travel), CLAIM grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__claim_assessment_summary, the single source_model of sat_claim_assessment_summary_mt.
{%- set sources = [
    {
        'model': 'stg_mt__clm_clmd',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(claimno),'') is not null then nullif(trim(claimno), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'net_assessed_amount', 'tgt': 'net_assessed_amount', 'cast': None},
            {'expr': 'saving_amount', 'tgt': 'savings_amount', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'route_claim_through_advisory_committee', 'tgt': 'advisory_committee_referral_indicator', 'cast': None},
            {'expr': 'live_video_survey_flag', 'tgt': 'live_video_survey_indicator', 'cast': None},
            {'expr': 'scrutiny_status', 'tgt': 'scrutiny_status', 'cast': None},
            {'expr': 'col_64_vb_status', 'tgt': 'section_64vb_premium_realisation_status', 'cast': None},
            {'expr': 'spot_survey', 'tgt': 'spot_survey_indicator', 'cast': None},
            {'expr': 'survey_flag', 'tgt': 'survey_required_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'who_is_at_fault', 'tgt': 'at_fault_party_description', 'cast': None},
            {'expr': 'claim_admissible_comments_non_medical', 'tgt': 'non_medical_admissibility_comments', 'cast': None},
            {'expr': 'claim_admissible_non_medical', 'tgt': 'non_medical_admissibility_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['net_assessed_amount', 'advisory_committee_referral_indicator', 'at_fault_party_description', 'live_video_survey_indicator', 'non_medical_admissibility_comments', 'non_medical_admissibility_indicator', 'savings_amount', 'scrutiny_status', 'section_64vb_premium_realisation_status', 'spot_survey_indicator', 'survey_required_indicator'] -%}
{%- set coalesce_rules = {
    'net_assessed_amount': ['t0'],
    'advisory_committee_referral_indicator': ['t1'],
    'at_fault_party_description': ['t2'],
    'live_video_survey_indicator': ['t1'],
    'non_medical_admissibility_comments': ['t2'],
    'non_medical_admissibility_indicator': ['t2'],
    'savings_amount': ['t0'],
    'scrutiny_status': ['t1'],
    'section_64vb_premium_realisation_status': ['t1'],
    'spot_survey_indicator': ['t1'],
    'survey_required_indicator': ['t1']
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
