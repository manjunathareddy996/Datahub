{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PARTY_ONBOARDING_JOURNEY_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__party_onboarding_journey, the single source_model of sat_party_onboarding_journey_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': '(application_date)::timestamp_ntz', 'tgt': 'onboarding_start_date', 'cast': None},
            {'expr': 'previous_company_name', 'tgt': 'previous_employer_name', 'cast': None},
            {'expr': 'experiencein_yrs', 'tgt': 'prior_work_experience_years', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'rejected_reason', 'tgt': 'application_rejection_reason', 'cast': None},
            {'expr': '(date_of_issue_of_appointment)::timestamp_ntz', 'tgt': 'appointmentletterissuedate', 'cast': None},
            {'expr': 'approved_by', 'tgt': 'approvedbyreference', 'cast': None},
            {'expr': 'assign_to_ilm', 'tgt': 'assignedtoilmindicator', 'cast': None},
            {'expr': 'calculator_urn_number', 'tgt': 'calculatorurnnumber', 'cast': None},
            {'expr': 'background_of_candidate', 'tgt': 'candidate_background_description', 'cast': None},
            {'expr': 'claims_team_recommendation', 'tgt': 'claimsteamrecommendation', 'cast': None},
            {'expr': 'closure_by', 'tgt': 'closurebyreference', 'cast': None},
            {'expr': 'communication_skills', 'tgt': 'communicationskillsrating', 'cast': None},
            {'expr': 'declaration', 'tgt': 'declarationtext', 'cast': None},
            {'expr': 'investigator_enrollment_form', 'tgt': 'enrolmentformreceivedindicator', 'cast': None},
            {'expr': 'search_from_gc', 'tgt': 'groupcompanysourcedindicator', 'cast': None},
            {'expr': 'initiated_by', 'tgt': 'initiatedbyreference', 'cast': None},
            {'expr': 'insurancebankingfinancial_experience', 'tgt': 'insurancebankingfinancialservicesexperience', 'cast': None},
            {'expr': 'mandatory_document', 'tgt': 'mandatorydocumentsubmittedindicator', 'cast': None},
            {'expr': 'previous_company_location', 'tgt': 'previous_employer_location', 'cast': None},
            {'expr': 'previous_company_parent_imd_code', 'tgt': 'previous_employer_parent_intermediary_code', 'cast': None},
            {'expr': 'previous_company_parent_subimd_code', 'tgt': 'previous_employer_parent_sub_intermediary_code', 'cast': None},
            {'expr': 'previous_details', 'tgt': 'previousengagementdetail', 'cast': None},
            {'expr': 'name_of_nongeneral_insurer_worked_for', 'tgt': 'previous_non_general_insurer_name', 'cast': None},
            {'expr': 'reason_for_leaving_remarks', 'tgt': 'reason_for_leaving_previous_employer', 'cast': None},
            {'expr': 'register_flag', 'tgt': 'registeredindicator', 'cast': None},
            {'expr': 'which_product_training', 'tgt': 'trainedproductreference', 'cast': None},
            {'expr': 'requirement_of_training', 'tgt': 'trainingrequiredindicator', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['onboarding_start_date', 'previous_employer_name', 'prior_work_experience_years', 'application_rejection_reason', 'appointmentletterissuedate', 'approvedbyreference', 'assignedtoilmindicator', 'calculatorurnnumber', 'candidate_background_description', 'claimsteamrecommendation', 'closurebyreference', 'communicationskillsrating', 'declarationtext', 'enrolmentformreceivedindicator', 'groupcompanysourcedindicator', 'initiatedbyreference', 'insurancebankingfinancialservicesexperience', 'mandatorydocumentsubmittedindicator', 'previous_employer_location', 'previous_employer_parent_intermediary_code', 'previous_employer_parent_sub_intermediary_code', 'previousengagementdetail', 'previous_non_general_insurer_name', 'reason_for_leaving_previous_employer', 'registeredindicator', 'trainedproductreference', 'trainingrequiredindicator'] -%}
{%- set coalesce_rules = {
    'onboarding_start_date': ['t0'],
    'previous_employer_name': ['t0'],
    'prior_work_experience_years': ['t0'],
    'application_rejection_reason': ['t1'],
    'appointmentletterissuedate': ['t1'],
    'approvedbyreference': ['t1'],
    'assignedtoilmindicator': ['t1'],
    'calculatorurnnumber': ['t1'],
    'candidate_background_description': ['t1'],
    'claimsteamrecommendation': ['t1'],
    'closurebyreference': ['t1'],
    'communicationskillsrating': ['t1'],
    'declarationtext': ['t1'],
    'enrolmentformreceivedindicator': ['t1'],
    'groupcompanysourcedindicator': ['t1'],
    'initiatedbyreference': ['t1'],
    'insurancebankingfinancialservicesexperience': ['t1'],
    'mandatorydocumentsubmittedindicator': ['t1'],
    'previous_employer_location': ['t1'],
    'previous_employer_parent_intermediary_code': ['t1'],
    'previous_employer_parent_sub_intermediary_code': ['t1'],
    'previousengagementdetail': ['t1'],
    'previous_non_general_insurer_name': ['t1'],
    'reason_for_leaving_previous_employer': ['t1'],
    'registeredindicator': ['t1'],
    'trainedproductreference': ['t1'],
    'trainingrequiredindicator': ['t1']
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
