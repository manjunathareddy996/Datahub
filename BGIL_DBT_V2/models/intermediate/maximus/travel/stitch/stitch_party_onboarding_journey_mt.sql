{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_ONBOARDING_JOURNEY_MT (Maximus Travel), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__party_onboarding_journey, the single source_model of sat_party_onboarding_journey_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_prp_pp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'exam_details', 'tgt': 'examination_reference', 'cast': None},
            {'expr': 'application_date', 'tgt': 'onboarding_start_date', 'cast': 'timestamp_ntz'},
            {'expr': 'previous_company_name', 'tgt': 'previous_employer_name', 'cast': None},
            {'expr': 'no_of_years_of_work_experience', 'tgt': 'prior_work_experience_years', 'cast': None},
            {'expr': 'rejected_reason', 'tgt': 'application_rejection_reason', 'cast': None},
            {'expr': 'category_of_appointment', 'tgt': 'appointment_category', 'cast': None},
            {'expr': 'date_of_issue_of_appointment', 'tgt': 'appointment_issue_date', 'cast': 'timestamp_ntz'},
            {'expr': 'background_of_candidate', 'tgt': 'candidate_background_summary', 'cast': None},
            {'expr': 'examinations_details_for_irda_code', 'tgt': 'irda_code_examination_details', 'cast': None},
            {'expr': 'declaration', 'tgt': 'party_declaration_text', 'cast': None},
            {'expr': 'previous_company_location', 'tgt': 'previous_employer_location', 'cast': None},
            {'expr': 'previous_company_parent_imd_code', 'tgt': 'previous_employer_parent_intermediary_code', 'cast': None},
            {'expr': 'previous_company_parent_subimd_code', 'tgt': 'previous_employer_parent_sub_intermediary_code', 'cast': None},
            {'expr': 'name_of_nongeneral_insurer_worked_for', 'tgt': 'previous_non_general_insurer_name', 'cast': None},
            {'expr': 'insurancebankingfinancial_experience', 'tgt': 'prior_financial_sector_experience', 'cast': None},
            {'expr': 'reason_for_leaving_remarks', 'tgt': 'reason_for_leaving_previous_employer', 'cast': None},
            {'expr': 'date_of_acceptance_of_resignation', 'tgt': 'resignation_acceptance_date', 'cast': 'timestamp_ntz'},
            {'expr': 'date_of_submitting_resignation', 'tgt': 'resignation_submission_date', 'cast': 'timestamp_ntz'}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_pol_ins_mbr_pp_sp_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(w0_party_code),'') is not null then nullif(trim(w0_party_code), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'rejected_reason', 'tgt': 'application_rejection_reason', 'cast': None},
            {'expr': 'declaration', 'tgt': 'party_declaration_text', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['examination_reference', 'onboarding_start_date', 'previous_employer_name', 'prior_work_experience_years', 'application_rejection_reason', 'appointment_category', 'appointment_issue_date', 'candidate_background_summary', 'irda_code_examination_details', 'party_declaration_text', 'previous_employer_location', 'previous_employer_parent_intermediary_code', 'previous_employer_parent_sub_intermediary_code', 'previous_non_general_insurer_name', 'prior_financial_sector_experience', 'reason_for_leaving_previous_employer', 'resignation_acceptance_date', 'resignation_submission_date'] -%}
{%- set coalesce_rules = {
    'examination_reference': ['t0'],
    'onboarding_start_date': ['t0'],
    'previous_employer_name': ['t0'],
    'prior_work_experience_years': ['t0'],
    'application_rejection_reason': ['t0', 't1'],
    'appointment_category': ['t0'],
    'appointment_issue_date': ['t0'],
    'candidate_background_summary': ['t0'],
    'irda_code_examination_details': ['t0'],
    'party_declaration_text': ['t0', 't1'],
    'previous_employer_location': ['t0'],
    'previous_employer_parent_intermediary_code': ['t0'],
    'previous_employer_parent_sub_intermediary_code': ['t0'],
    'previous_non_general_insurer_name': ['t0'],
    'prior_financial_sector_experience': ['t0'],
    'reason_for_leaving_previous_employer': ['t0'],
    'resignation_acceptance_date': ['t0'],
    'resignation_submission_date': ['t0']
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
