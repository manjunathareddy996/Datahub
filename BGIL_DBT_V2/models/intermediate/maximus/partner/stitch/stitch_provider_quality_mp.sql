{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PROVIDER_QUALITY_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__provider_quality, the single source_model of sat_provider_quality_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'claims_size', 'tgt': 'averageclaimamount', 'cast': None},
            {'expr': 'average_claims', 'tgt': 'claimvolume', 'cast': None},
            {'expr': 'overall_rating', 'tgt': 'quality_rating', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'error_committed_during_assessment', 'tgt': 'assessmenterrordescription', 'cast': None},
            {'expr': 'quality_of_assessment_report', 'tgt': 'assessmentreportqualityscore', 'cast': None},
            {'expr': 'average_admission_time', 'tgt': 'average_admission_time', 'cast': None},
            {'expr': 'average_discharge_time', 'tgt': 'average_discharge_time', 'cast': None},
            {'expr': 'average_length_of_stay_for_medical_cases', 'tgt': 'averagelengthofstaymedicalcases', 'cast': None},
            {'expr': 'average_length_of_stay_for_surgical_cases', 'tgt': 'averagelengthofstaysurgicalcases', 'cast': None},
            {'expr': 'bed_occupancy_rate_in_hospital', 'tgt': 'bed_occupancy_rate', 'cast': None},
            {'expr': 'certification_no', 'tgt': 'certificationnumber', 'cast': None},
            {'expr': 'certification', 'tgt': 'certificationtype', 'cast': None},
            {'expr': 'score_of_city', 'tgt': 'cityscore', 'cast': None},
            {'expr': 'c_section_rate', 'tgt': 'csectionrate', 'cast': None},
            {'expr': 'score_of_discount', 'tgt': 'discountscore', 'cast': None},
            {'expr': 'discrepancy', 'tgt': 'discrepancynoted', 'cast': None},
            {'expr': 'recommendation', 'tgt': 'empanelmentrecommendation', 'cast': None},
            {'expr': 'evaluation_log_information', 'tgt': 'evaluationloginformation', 'cast': None},
            {'expr': 'final_rating_and_recommendation', 'tgt': 'evaluationrecommendation', 'cast': None},
            {'expr': 'evaluation_report', 'tgt': 'evaluationreportreference', 'cast': None},
            {'expr': 'ilm_feedback', 'tgt': 'ilmreviewfeedback', 'cast': None},
            {'expr': 'ilm_remarks', 'tgt': 'ilmreviewremarks', 'cast': None},
            {'expr': 'coding_procedure_followed_by_medical_records_department', 'tgt': 'medicalrecordscodingprocedure', 'cast': None},
            {'expr': 'volume_of_cases_from_other_industry_monthlyfor_bagic', 'tgt': 'monthlycasevolumeotherindustrydedicated', 'cast': None},
            {'expr': 'volume_of_cases_from_other_industry_monthly_total', 'tgt': 'monthlycasevolumeotherindustrytotal', 'cast': None},
            {'expr': 'volume_of_cases_from_other_insurance_company_monthlyfor_bagic', 'tgt': 'monthlycasevolumeotherinsurerdedicated', 'cast': None},
            {'expr': 'volume_of_cases_from_other_insurance_company_monthlytotal', 'tgt': 'monthlycasevolumeotherinsurertotal', 'cast': None},
            {'expr': 'proactive_approach_in_decision_making', 'tgt': 'proactivedecisionmakingscore', 'cast': None},
            {'expr': 'hospital_grade', 'tgt': 'providergrade', 'cast': None},
            {'expr': 'hospital_qualifier', 'tgt': 'providerqualifier', 'cast': None},
            {'expr': '(qrs_date)::timestamp_ntz', 'tgt': 'qrsevaluationdate', 'cast': None},
            {'expr': 'qrs_status', 'tgt': 'qrsstatus', 'cast': None},
            {'expr': 'qrs_type', 'tgt': 'qrstype', 'cast': None},
            {'expr': 'quality_check_for_bagic', 'tgt': 'qualitycheckstaffcountdedicated', 'cast': None},
            {'expr': 'quality_check_total', 'tgt': 'qualitycheckstaffcounttotal', 'cast': None},
            {'expr': 'rc_regional_coordinators_remark', 'tgt': 'regionalcoordinatorremark', 'cast': None},
            {'expr': 'medical_audit_on_regular_basis', 'tgt': 'regularmedicalauditindicator', 'cast': None},
            {'expr': 'feed_back_from_repairer_behavior', 'tgt': 'repairerconductfeedback', 'cast': None},
            {'expr': 'hospital_visited_by', 'tgt': 'sitevisitconductedby', 'cast': None},
            {'expr': 'hospital_visited', 'tgt': 'sitevisitconductedindicator', 'cast': None},
            {'expr': '(hospital_visit_date)::timestamp_ntz', 'tgt': 'sitevisitdate', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['averageclaimamount', 'claimvolume', 'quality_rating', 'assessmenterrordescription', 'assessmentreportqualityscore', 'average_admission_time', 'average_discharge_time', 'averagelengthofstaymedicalcases', 'averagelengthofstaysurgicalcases', 'bed_occupancy_rate', 'certificationnumber', 'certificationtype', 'cityscore', 'csectionrate', 'discountscore', 'discrepancynoted', 'empanelmentrecommendation', 'evaluationloginformation', 'evaluationrecommendation', 'evaluationreportreference', 'ilmreviewfeedback', 'ilmreviewremarks', 'medicalrecordscodingprocedure', 'monthlycasevolumeotherindustrydedicated', 'monthlycasevolumeotherindustrytotal', 'monthlycasevolumeotherinsurerdedicated', 'monthlycasevolumeotherinsurertotal', 'proactivedecisionmakingscore', 'providergrade', 'providerqualifier', 'qrsevaluationdate', 'qrsstatus', 'qrstype', 'qualitycheckstaffcountdedicated', 'qualitycheckstaffcounttotal', 'regionalcoordinatorremark', 'regularmedicalauditindicator', 'repairerconductfeedback', 'sitevisitconductedby', 'sitevisitconductedindicator', 'sitevisitdate'] -%}
{%- set coalesce_rules = {
    'averageclaimamount': ['t0'],
    'claimvolume': ['t0'],
    'quality_rating': ['t0'],
    'assessmenterrordescription': ['t1'],
    'assessmentreportqualityscore': ['t1'],
    'average_admission_time': ['t1'],
    'average_discharge_time': ['t1'],
    'averagelengthofstaymedicalcases': ['t1'],
    'averagelengthofstaysurgicalcases': ['t1'],
    'bed_occupancy_rate': ['t1'],
    'certificationnumber': ['t1'],
    'certificationtype': ['t1'],
    'cityscore': ['t1'],
    'csectionrate': ['t1'],
    'discountscore': ['t1'],
    'discrepancynoted': ['t1'],
    'empanelmentrecommendation': ['t1'],
    'evaluationloginformation': ['t1'],
    'evaluationrecommendation': ['t1'],
    'evaluationreportreference': ['t1'],
    'ilmreviewfeedback': ['t1'],
    'ilmreviewremarks': ['t1'],
    'medicalrecordscodingprocedure': ['t1'],
    'monthlycasevolumeotherindustrydedicated': ['t1'],
    'monthlycasevolumeotherindustrytotal': ['t1'],
    'monthlycasevolumeotherinsurerdedicated': ['t1'],
    'monthlycasevolumeotherinsurertotal': ['t1'],
    'proactivedecisionmakingscore': ['t1'],
    'providergrade': ['t1'],
    'providerqualifier': ['t1'],
    'qrsevaluationdate': ['t1'],
    'qrsstatus': ['t1'],
    'qrstype': ['t1'],
    'qualitycheckstaffcountdedicated': ['t1'],
    'qualitycheckstaffcounttotal': ['t1'],
    'regionalcoordinatorremark': ['t1'],
    'regularmedicalauditindicator': ['t1'],
    'repairerconductfeedback': ['t1'],
    'sitevisitconductedby': ['t1'],
    'sitevisitconductedindicator': ['t1'],
    'sitevisitdate': ['t1']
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
