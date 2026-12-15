{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for LNK_ROLE_PROVIDER_OP (Opus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__lnk_role_provider, the single source_model of sat_lnk_role_provider_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_hm_hospital_master',
        'alias': 't0',
        'key_expr': 'hosid',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'date_of_sup', 'tgt': 'empanelment_date', 'cast': None},
            {'expr': 'hos_status', 'tgt': 'network_indicator', 'cast': None},
            {'expr': 'preferred_flag', 'tgt': 'preferred_provider_indicator', 'cast': None},
            {'expr': 'hosp_type', 'tgt': 'provider_type', 'cast': None},
            {'expr': 'hosp_speciality', 'tgt': 'specialisation', 'cast': None},
            {'expr': 'designation', 'tgt': 'contact_person_designation', 'cast': None},
            {'expr': 'contact_person', 'tgt': 'contact_person_name', 'cast': None},
            {'expr': 'diagno_yn', 'tgt': 'diagno_yn', 'cast': None},
            {'expr': 'empanel_date', 'tgt': 'empanel_date', 'cast': None},
            {'expr': 'hosp_spec_type', 'tgt': 'hosp_spec_type', 'cast': None},
            {'expr': 'network_type', 'tgt': 'network_type', 'cast': None},
            {'expr': 'priority_flg', 'tgt': 'priority_flg', 'cast': None}
        ],
        'source_tag': 'BJAZ_HM_HOSPITAL_MASTER'
    },
    {
        'model': 'stg_op__clm_suppliers',
        'alias': 't1',
        'key_expr': 'part_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'eff_date', 'tgt': 'empanelment_date', 'cast': None},
            {'expr': 'supp_status', 'tgt': 'empanelment_status', 'cast': None},
            {'expr': 'supp_type', 'tgt': 'provider_type', 'cast': None},
            {'expr': 'exp_date', 'tgt': 're_empanelment_due_date', 'cast': None},
            {'expr': 'supp_id', 'tgt': 'supplier_id', 'cast': None}
        ],
        'source_tag': 'CLM_SUPPLIERS'
    },
    {
        'model': 'stg_op__bjaz_clm_supp_extn',
        'alias': 't2',
        'key_expr': 'partner_id',
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'bagic_location', 'tgt': 'bagic_location', 'cast': None},
            {'expr': 'claim_near_me_flag', 'tgt': 'claim_near_me_flag', 'cast': None},
            {'expr': 'class', 'tgt': 'class', 'cast': None},
            {'expr': 'comp_type', 'tgt': 'comp_type', 'cast': None},
            {'expr': 'contact_person_name', 'tgt': 'contact_person_name', 'cast': None},
            {'expr': 'con_expertise', 'tgt': 'con_expertise', 'cast': None},
            {'expr': 'covered_area', 'tgt': 'covered_area', 'cast': None},
            {'expr': 'dealer_code', 'tgt': 'dealer_code', 'cast': None},
            {'expr': 'deductible_exempt', 'tgt': 'deductible_exempt', 'cast': None},
            {'expr': 'ew_white_goods_flg', 'tgt': 'ew_white_goods_flg', 'cast': None},
            {'expr': 'exp_lob_engineering_flg', 'tgt': 'exp_lob_engineering_flg', 'cast': None},
            {'expr': 'exp_lob_fire_flg', 'tgt': 'exp_lob_fire_flg', 'cast': None},
            {'expr': 'exp_lob_loss_profit_flg', 'tgt': 'exp_lob_loss_profit_flg', 'cast': None},
            {'expr': 'exp_lob_marine_hull_flg', 'tgt': 'exp_lob_marine_hull_flg', 'cast': None},
            {'expr': 'exp_lob_marin_cargo_flg', 'tgt': 'exp_lob_marin_cargo_flg', 'cast': None},
            {'expr': 'exp_lob_miscell_flg', 'tgt': 'exp_lob_miscell_flg', 'cast': None},
            {'expr': 'exp_lob_motor_flg', 'tgt': 'exp_lob_motor_flg', 'cast': None},
            {'expr': 'exp_lob_workman_comp_flg', 'tgt': 'exp_lob_workman_comp_flg', 'cast': None},
            {'expr': 'grade', 'tgt': 'grade', 'cast': None},
            {'expr': 'invoice_pattern', 'tgt': 'invoice_pattern', 'cast': None},
            {'expr': 'irn_flag', 'tgt': 'irn_flag', 'cast': None},
            {'expr': 'jw_flag', 'tgt': 'jw_flag', 'cast': None},
            {'expr': 'jw_id', 'tgt': 'jw_id', 'cast': None},
            {'expr': 'lvs_flag', 'tgt': 'lvs_flag', 'cast': None},
            {'expr': 'mou_status', 'tgt': 'mou_status', 'cast': None},
            {'expr': 'no_towing_vehicle', 'tgt': 'no_towing_vehicle', 'cast': None},
            {'expr': 'on_duty_flag', 'tgt': 'on_duty_flag', 'cast': None},
            {'expr': 'operation_place', 'tgt': 'operation_place', 'cast': None},
            {'expr': 'origin_comp', 'tgt': 'origin_comp', 'cast': None},
            {'expr': 'origin_cont', 'tgt': 'origin_cont', 'cast': None},
            {'expr': 'other_bagic_business', 'tgt': 'other_bagic_business', 'cast': None},
            {'expr': 'ownrship_dept', 'tgt': 'ownership_dept', 'cast': None},
            {'expr': 'priority', 'tgt': 'priority', 'cast': None},
            {'expr': 'spec_repairer', 'tgt': 'spec_repairer', 'cast': None},
            {'expr': 'supp_ownership', 'tgt': 'supp_ownership', 'cast': None},
            {'expr': 'supp_scope', 'tgt': 'supp_scope', 'cast': None},
            {'expr': 'towing_vehicle', 'tgt': 'towing_vehicle', 'cast': None},
            {'expr': 'workshop_category', 'tgt': 'workshop_category', 'cast': None},
            {'expr': 'workshop_class', 'tgt': 'workshop_class', 'cast': None},
            {'expr': 'workshop_name', 'tgt': 'workshop_name', 'cast': None}
        ],
        'source_tag': 'BJAZ_CLM_SUPP_EXTN'
    }
] -%}
{%- set output_columns = ['empanelment_date', 'empanelment_status', 'network_indicator', 'preferred_provider_indicator', 'provider_type', 're_empanelment_due_date', 'specialisation', 'supplier_id', 'bagic_location', 'claim_near_me_flag', 'class', 'comp_type', 'contact_person_designation', 'contact_person_name', 'con_expertise', 'covered_area', 'dealer_code', 'deductible_exempt', 'diagno_yn', 'empanel_date', 'ew_white_goods_flg', 'exp_lob_engineering_flg', 'exp_lob_fire_flg', 'exp_lob_loss_profit_flg', 'exp_lob_marine_hull_flg', 'exp_lob_marin_cargo_flg', 'exp_lob_miscell_flg', 'exp_lob_motor_flg', 'exp_lob_workman_comp_flg', 'grade', 'hosp_spec_type', 'invoice_pattern', 'irn_flag', 'jw_flag', 'jw_id', 'lvs_flag', 'mou_status', 'network_type', 'no_towing_vehicle', 'on_duty_flag', 'operation_place', 'origin_comp', 'origin_cont', 'other_bagic_business', 'ownership_dept', 'priority', 'priority_flg', 'spec_repairer', 'supp_ownership', 'supp_scope', 'towing_vehicle', 'workshop_category', 'workshop_class', 'workshop_name'] -%}
{%- set coalesce_rules = {
    'empanelment_date': ['t0', 't1'],
    'empanelment_status': ['t1'],
    'network_indicator': ['t0'],
    'preferred_provider_indicator': ['t0'],
    'provider_type': ['t0', 't1'],
    're_empanelment_due_date': ['t1'],
    'specialisation': ['t0'],
    'supplier_id': ['t1'],
    'bagic_location': ['t2'],
    'claim_near_me_flag': ['t2'],
    'class': ['t2'],
    'comp_type': ['t2'],
    'contact_person_designation': ['t0'],
    'contact_person_name': ['t0', 't2'],
    'con_expertise': ['t2'],
    'covered_area': ['t2'],
    'dealer_code': ['t2'],
    'deductible_exempt': ['t2'],
    'diagno_yn': ['t0'],
    'empanel_date': ['t0'],
    'ew_white_goods_flg': ['t2'],
    'exp_lob_engineering_flg': ['t2'],
    'exp_lob_fire_flg': ['t2'],
    'exp_lob_loss_profit_flg': ['t2'],
    'exp_lob_marine_hull_flg': ['t2'],
    'exp_lob_marin_cargo_flg': ['t2'],
    'exp_lob_miscell_flg': ['t2'],
    'exp_lob_motor_flg': ['t2'],
    'exp_lob_workman_comp_flg': ['t2'],
    'grade': ['t2'],
    'hosp_spec_type': ['t0'],
    'invoice_pattern': ['t2'],
    'irn_flag': ['t2'],
    'jw_flag': ['t2'],
    'jw_id': ['t2'],
    'lvs_flag': ['t2'],
    'mou_status': ['t2'],
    'network_type': ['t0'],
    'no_towing_vehicle': ['t2'],
    'on_duty_flag': ['t2'],
    'operation_place': ['t2'],
    'origin_comp': ['t2'],
    'origin_cont': ['t2'],
    'other_bagic_business': ['t2'],
    'ownership_dept': ['t2'],
    'priority': ['t2'],
    'priority_flg': ['t0'],
    'spec_repairer': ['t2'],
    'supp_ownership': ['t2'],
    'supp_scope': ['t2'],
    'towing_vehicle': ['t2'],
    'workshop_category': ['t2'],
    'workshop_class': ['t2'],
    'workshop_name': ['t2']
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
