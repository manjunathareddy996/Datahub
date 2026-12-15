{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_INSURED_MT (Maximus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__risk_person_insured, the single source_model of sat_risk_person_insured_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__uwr_pol_ins_rskp_sp_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_number),''), nullif(trim(foreign_key),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || coalesce(nullif(trim(w0_policy_number), ''), nullif(trim(foreign_key), '')) || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(insured_name, insured_person_name)', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member_type', 'tgt': 'member_type', 'cast': None},
            {'expr': 'ped_details', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'ped', 'tgt': 'pre_existing_disease_indicator', 'cast': None},
            {'expr': 'do_you_smoke_or_consume_tobacco', 'tgt': 'smoker_indicator', 'cast': None},
            {'expr': 'drink_alcohol', 'tgt': 'alcohol_use_indicator', 'cast': None},
            {'expr': 'employee_number', 'tgt': 'employee_number', 'cast': None},
            {'expr': 'good_health_declaration_flag', 'tgt': 'good_health_declaration_indicator', 'cast': None},
            {'expr': 'is_the_insured_same_as_policy_holder', 'tgt': 'insured_same_as_policyholder_indicator', 'cast': None},
            {'expr': 'medical_check', 'tgt': 'medical_check_required_indicator', 'cast': None},
            {'expr': 'nominee_details', 'tgt': 'nominee_details', 'cast': None},
            {'expr': 'insurance_details_if_any_healthpa_etc', 'tgt': 'other_insurance_held_detail', 'cast': None},
            {'expr': 'claim_details', 'tgt': 'previous_claim_declaration_detail', 'cast': None},
            {'expr': 'do_you_do_recreational_drug_use', 'tgt': 'recreational_drug_use_indicator', 'cast': None},
            {'expr': 'relationship_to_insured', 'tgt': 'relationship_to_primary_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_RISK_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__uwr_qpd_rskl_rskp_rl_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when coalesce(nullif(trim(w0_policy_quote_number),''), nullif(trim(w1_pol_risk_id),'')) is not null then 'RISK:' || nullif(trim(w0_policy_quote_number), '') || '#' || nullif(trim(w1_pol_risk_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(insured_name, insured_person_name)', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member_type', 'tgt': 'member_type', 'cast': None},
            {'expr': 'ped_details', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'ped', 'tgt': 'pre_existing_disease_indicator', 'cast': None},
            {'expr': 'do_you_smoke_or_consume_tobacco', 'tgt': 'smoker_indicator', 'cast': None},
            {'expr': 'drink_alcohol', 'tgt': 'alcohol_use_indicator', 'cast': None},
            {'expr': 'employee_number', 'tgt': 'employee_number', 'cast': None},
            {'expr': 'good_health_declaration_flag', 'tgt': 'good_health_declaration_indicator', 'cast': None},
            {'expr': 'is_the_insured_same_as_policy_holder', 'tgt': 'insured_same_as_policyholder_indicator', 'cast': None},
            {'expr': 'medical_check', 'tgt': 'medical_check_required_indicator', 'cast': None},
            {'expr': 'nominee_details', 'tgt': 'nominee_details', 'cast': None},
            {'expr': 'insurance_details_if_any_healthpa_etc', 'tgt': 'other_insurance_held_detail', 'cast': None},
            {'expr': 'claim_details', 'tgt': 'previous_claim_declaration_detail', 'cast': None},
            {'expr': 'do_you_do_recreational_drug_use', 'tgt': 'recreational_drug_use_indicator', 'cast': None},
            {'expr': 'relationship_to_insured', 'tgt': 'relationship_to_primary_insured', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_RISK_LIST_RISK_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['insured_member_name', 'member_type', 'pre_existing_disease_description', 'pre_existing_disease_indicator', 'smoker_indicator', 'alcohol_use_indicator', 'employee_number', 'good_health_declaration_indicator', 'insured_same_as_policyholder_indicator', 'medical_check_required_indicator', 'nominee_details', 'other_insurance_held_detail', 'previous_claim_declaration_detail', 'recreational_drug_use_indicator', 'relationship_to_primary_insured'] -%}
{%- set coalesce_rules = {
    'insured_member_name': ['t0', 't1'],
    'member_type': ['t0', 't1'],
    'pre_existing_disease_description': ['t0', 't1'],
    'pre_existing_disease_indicator': ['t0', 't1'],
    'smoker_indicator': ['t0', 't1'],
    'alcohol_use_indicator': ['t0', 't1'],
    'employee_number': ['t0', 't1'],
    'good_health_declaration_indicator': ['t0', 't1'],
    'insured_same_as_policyholder_indicator': ['t0', 't1'],
    'medical_check_required_indicator': ['t0', 't1'],
    'nominee_details': ['t0', 't1'],
    'other_insurance_held_detail': ['t0', 't1'],
    'previous_claim_declaration_detail': ['t0', 't1'],
    'recreational_drug_use_indicator': ['t0', 't1'],
    'relationship_to_primary_insured': ['t0', 't1']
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
