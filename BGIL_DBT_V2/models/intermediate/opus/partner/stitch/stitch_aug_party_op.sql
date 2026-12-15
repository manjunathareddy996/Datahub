{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for AUG_PARTY_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__aug_party, the single source_model of sat_aug_party_op.
{%- set sources = [
    {
        'model': 'stg_op__azbj_partner_extn',
        'alias': 't0',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'ecs_status', 'tgt': 'ecs_mandate_status', 'cast': None},
            {'expr': 'existing_cust', 'tgt': 'existing_customer_indicator', 'cast': None},
            {'expr': 'hni_flag', 'tgt': 'hni_flag', 'cast': None},
            {'expr': 'it_status', 'tgt': 'it_status', 'cast': None},
            {'expr': 'daughters', 'tgt': 'number_of_daughters', 'cast': None},
            {'expr': 'sons', 'tgt': 'number_of_sons', 'cast': None},
            {'expr': 'parent_id', 'tgt': 'parent_entity_reference', 'cast': None},
            {'expr': 'website', 'tgt': 'website_url', 'cast': None}
        ],
        'source_tag': 'AZBJ_PARTNER_EXTN'
    },
    {
        'model': 'stg_op__bjaz_intermediary',
        'alias': 't1',
        'key_expr': 'intermediary_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'it_return_2yr', 'tgt': 'it_return_2yr', 'cast': None},
            {'expr': 'pan_aadhar_linked', 'tgt': 'pan_aadhaar_linked', 'cast': None},
            {'expr': 'website_link', 'tgt': 'website_url', 'cast': None}
        ],
        'source_tag': 'BJAZ_INTERMEDIARY'
    },
    {
        'model': 'stg_op__bjaz_ec_mem_dtls_extn',
        'alias': 't2',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'pregnant_months', 'tgt': 'pregnant_months', 'cast': None},
            {'expr': 'claimed_for', 'tgt': 'prior_claim_reason', 'cast': None},
            {'expr': 'smoke_consump', 'tgt': 'smoke_consump', 'cast': None}
        ],
        'source_tag': 'BJAZ_EC_MEM_DTLS_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hcf_member_dtls',
        'alias': 't3',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'bmi_flag', 'tgt': 'bmi_flag', 'cast': None}
        ],
        'source_tag': 'BJAZ_HCF_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_spp_member_dtls',
        'alias': 't4',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'bmi', 'tgt': 'bmi', 'cast': None},
            {'expr': 'height_feet', 'tgt': 'height_feet', 'cast': None},
            {'expr': 'height_inches', 'tgt': 'height_inches', 'cast': None},
            {'expr': 'other_occ', 'tgt': 'other_occ', 'cast': None}
        ],
        'source_tag': 'BJAZ_SPP_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hc_part_extn',
        'alias': 't5',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'date_of_birth_m', 'tgt': 'date_of_birth_m', 'cast': None}
        ],
        'source_tag': 'BJAZ_HC_PART_EXTN'
    },
    {
        'model': 'stg_op__cp_partners',
        'alias': 't6',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'cause_of_death', 'tgt': 'cause_of_death', 'cast': None},
            {'expr': 'proof_of_death', 'tgt': 'proof_of_death_type', 'cast': None}
        ],
        'source_tag': 'CP_PARTNERS'
    },
    {
        'model': 'stg_op__bjaz_clm_supp_extn',
        'alias': 't7',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'adhaar_pan_link_flag', 'tgt': 'aadhaar_pan_link_flag', 'cast': None},
            {'expr': 'mrg_anniversiry', 'tgt': 'marriage_anniversary_date', 'cast': None},
            {'expr': 'pan_ack_dt', 'tgt': 'pan_ack_dt', 'cast': None},
            {'expr': 'pan_app_no', 'tgt': 'pan_app_no', 'cast': None},
            {'expr': 'pan_status', 'tgt': 'pan_status', 'cast': None},
            {'expr': 'two_yr_itr_flag', 'tgt': 'two_yr_itr_flag', 'cast': None}
        ],
        'source_tag': 'BJAZ_CLM_SUPP_EXTN'
    },
    {
        'model': 'stg_op__bjaz_hm_member_dtls',
        'alias': 't8',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'monthly_salary', 'tgt': 'monthly_salary', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_MEMBER_DTLS'
    },
    {
        'model': 'stg_op__bjaz_hm_hospital_master',
        'alias': 't9',
        'key_expr': 'hosid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'imps_active_date', 'tgt': 'imps_active_date', 'cast': None},
            {'expr': 'imps_end_date', 'tgt': 'imps_end_date', 'cast': None},
            {'expr': 'payment_mode', 'tgt': 'payment_mode', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_HOSPITAL_MASTER'
    }
] -%}
{%- set output_columns = ['aadhaar_pan_link_flag', 'bmi', 'bmi_flag', 'cause_of_death', 'date_of_birth_m', 'ecs_mandate_status', 'existing_customer_indicator', 'height_feet', 'height_inches', 'hni_flag', 'imps_active_date', 'imps_end_date', 'it_return_2yr', 'it_status', 'marriage_anniversary_date', 'monthly_salary', 'number_of_daughters', 'number_of_sons', 'other_occ', 'pan_aadhaar_linked', 'pan_ack_dt', 'pan_app_no', 'pan_status', 'parent_entity_reference', 'payment_mode', 'pregnant_months', 'prior_claim_reason', 'proof_of_death_type', 'smoke_consump', 'two_yr_itr_flag', 'website_url'] -%}
{%- set coalesce_rules = {
    'aadhaar_pan_link_flag': ['t7'],
    'bmi': ['t4'],
    'bmi_flag': ['t3'],
    'cause_of_death': ['t6'],
    'date_of_birth_m': ['t5'],
    'ecs_mandate_status': ['t0'],
    'existing_customer_indicator': ['t0'],
    'height_feet': ['t4'],
    'height_inches': ['t4'],
    'hni_flag': ['t0'],
    'imps_active_date': ['t9'],
    'imps_end_date': ['t9'],
    'it_return_2yr': ['t1'],
    'it_status': ['t0'],
    'marriage_anniversary_date': ['t7'],
    'monthly_salary': ['t8'],
    'number_of_daughters': ['t0'],
    'number_of_sons': ['t0'],
    'other_occ': ['t4'],
    'pan_aadhaar_linked': ['t1'],
    'pan_ack_dt': ['t7'],
    'pan_app_no': ['t7'],
    'pan_status': ['t7'],
    'parent_entity_reference': ['t0'],
    'payment_mode': ['t9'],
    'pregnant_months': ['t2'],
    'prior_claim_reason': ['t2'],
    'proof_of_death_type': ['t6'],
    'smoke_consump': ['t2'],
    'two_yr_itr_flag': ['t7'],
    'website_url': ['t0', 't1']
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
