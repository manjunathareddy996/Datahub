{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for CLAIM_HEALTH_DETAIL_MT (Maximus Travel), CLAIM grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__claim_health_detail, the single source_model of sat_claim_health_detail_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'icd_description', 'tgt': 'ailment_description', 'cast': None},
            {'expr': 'icd_code', 'tgt': 'icd_code', 'cast': None},
            {'expr': 'disease_category', 'tgt': 'disease_category', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(claimno),''), nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(claimno), ''), nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'final_diagnosis', 'tgt': 'ailment_description', 'cast': None},
            {'expr': 'medical_comments', 'tgt': 'health_claim_remarks', 'cast': None},
            {'expr': 'disease_category', 'tgt': 'disease_category', 'cast': None},
            {'expr': 'icd_description', 'tgt': 'icd_description', 'cast': None},
            {'expr': 'medically_admissible', 'tgt': 'medically_admissible_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_msp_msd_prop_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'icd_description', 'tgt': 'ailment_description', 'cast': None},
            {'expr': 'icd_code', 'tgt': 'icd_code', 'cast': None},
            {'expr': 'disease_category', 'tgt': 'disease_category', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmrsk_rska_properties_pv',
        'alias': 't3',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_claimno),''), nullif(trim(foreign_key),'')) is not null then coalesce(nullif(trim(w0_claimno), ''), nullif(trim(foreign_key), '')) end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'actual_date_of_admission_doa', 'tgt': 'admission_date', 'cast': 'timestamp_ntz'},
            {'expr': 'final_diagnosis', 'tgt': 'ailment_description', 'cast': None},
            {'expr': 'actual_date_of_discharge_dod', 'tgt': 'discharge_date', 'cast': 'timestamp_ntz'},
            {'expr': 'medical_comments', 'tgt': 'health_claim_remarks', 'cast': None},
            {'expr': 'icd_description', 'tgt': 'icd_code', 'cast': None},
            {'expr': 'hospitalization_days', 'tgt': 'length_of_stay', 'cast': None},
            {'expr': 'preexisting', 'tgt': 'pre_existing_disease_related_indicator', 'cast': None},
            {'expr': 'treating_doctor_details', 'tgt': 'treating_doctor_name', 'cast': None},
            {'expr': 'mode_of_treatment', 'tgt': 'treatment_type', 'cast': None},
            {'expr': 'adverse_medical_history', 'tgt': 'adverse_medical_history_description', 'cast': None},
            {'expr': 'disease_category', 'tgt': 'disease_category', 'cast': None},
            {'expr': 'preexisting_description', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'preexisting_illness', 'tgt': 'pre_existing_illness_description', 'cast': None},
            {'expr': 'system_of_medicine', 'tgt': 'system_of_medicine', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_RISK_RISK_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['admission_date', 'adverse_medical_history_description', 'ailment_description', 'discharge_date', 'disease_category', 'health_claim_remarks', 'icd_code', 'icd_description', 'length_of_stay', 'medically_admissible_indicator', 'pre_existing_disease_description', 'pre_existing_disease_related_indicator', 'pre_existing_illness_description', 'system_of_medicine', 'treating_doctor_name', 'treatment_type'] -%}
{%- set coalesce_rules = {
    'admission_date': ['t3'],
    'adverse_medical_history_description': ['t3'],
    'ailment_description': ['t0', 't1', 't2', 't3'],
    'discharge_date': ['t3'],
    'disease_category': ['t0', 't1', 't2', 't3'],
    'health_claim_remarks': ['t1', 't3'],
    'icd_code': ['t0', 't2', 't3'],
    'icd_description': ['t1'],
    'length_of_stay': ['t3'],
    'medically_admissible_indicator': ['t1'],
    'pre_existing_disease_description': ['t3'],
    'pre_existing_disease_related_indicator': ['t3'],
    'pre_existing_illness_description': ['t3'],
    'system_of_medicine': ['t3'],
    'treating_doctor_name': ['t3'],
    'treatment_type': ['t3']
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
