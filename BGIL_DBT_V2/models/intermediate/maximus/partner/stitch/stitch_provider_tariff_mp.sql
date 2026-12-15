{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for PROVIDER_TARIFF_MP (Maximus Partner), PARTY grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mp__provider_tariff, the single source_model of sat_provider_tariff_mp.
{%- set sources = [
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't0',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coalesce(discount_on_services, discount_percentage, early_payment_offer, msrp_less_)', 'tgt': 'discount_percentage', 'cast': None},
            {'expr': '(coalesce(cost_negotiation_start_date, step_down_option_for_room_rent_start_date))::timestamp_ntz', 'tgt': 'effective_date', 'cast': None},
            {'expr': '(coalesce(cost_negotiation_end_date, package_expiry_date, step_down_option_for_room_rent_end_date))::timestamp_ntz', 'tgt': 'expiry_date', 'cast': None},
            {'expr': 'coalesce(cost_negotiation, special_rate_applicable, special_tariff_applicable)', 'tgt': 'negotiatedindicator', 'cast': None},
            {'expr': 'package_rate', 'tgt': 'package_rate', 'cast': None},
            {'expr': 'coalesce(hospital_room_master, other_room, rooms_allowed_for_step_down, type_of_room_applicable)', 'tgt': 'roomcategory', 'cast': None},
            {'expr': 'coalesce(medicine_name, service_name)', 'tgt': 'service_description', 'cast': None},
            {'expr': 'coalesce(cd_or_photo_charges, labor_ot, labor_rate, neuro_icu_charges, parts_rate, per_visit_charges_outside_city_limit, per_visit_charges_within_city_limit, private, semi_private_room_ac, semi_private_room_non_ac, singleprivate_room_ac, singleprivate_room_non_ac, rate_per_km, service_charge, single_deluxe_room, special_rate, special_tariff, suite, triple_sharing_ac, triple_sharing_non_ac)', 'tgt': 'tariff_rate', 'cast': None},
            {'expr': 'coalesce(bagic_package_class, package_class)', 'tgt': 'tarifftier', 'cast': None}
        ],
        'source_tag': 'BUSINESS_PARTNERS_VW_DATA_PARTY_DETAIL_PARTY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mp__pd_prop_sp_pv',
        'alias': 't1',
        'key_expr': 'bagic_employee_code',
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'delayed_submission_discount_applicable', 'tgt': 'delayedsubmissiondiscountapplicableindicator', 'cast': None},
            {'expr': 'discount_and_loading', 'tgt': 'discountandloadingterms', 'cast': None},
            {'expr': 'discount_type', 'tgt': 'discounttype', 'cast': None},
            {'expr': 'flat_rate_basis', 'tgt': 'flatratebasisindicator', 'cast': None},
            {'expr': 'hospital_speciific_item_codes_in_bill', 'tgt': 'hospitalspecificbillitemcode', 'cast': None},
            {'expr': '(hospital_tariff_under_negotiation_end_date)::timestamp_ntz', 'tgt': 'negotiationenddate', 'cast': None},
            {'expr': 'hospital_tariff_under_negotiation_remarks', 'tgt': 'negotiationremarks', 'cast': None},
            {'expr': '(hospital_tariff_under_negotiation_start_date)::timestamp_ntz', 'tgt': 'negotiationstartdate', 'cast': None},
            {'expr': '(package_acceptance_date)::timestamp_ntz', 'tgt': 'packageacceptancedate', 'cast': None},
            {'expr': 'package_type', 'tgt': 'packagetype', 'cast': None},
            {'expr': 'step_down_applicable', 'tgt': 'stepdownapplicableindicator', 'cast': None},
            {'expr': 'surcharge', 'tgt': 'surchargepercentage', 'cast': None},
            {'expr': 'hospital_tariff_docs', 'tgt': 'tariffdocumentreference', 'cast': None},
            {'expr': 'view_tariff_docs', 'tgt': 'tariffdocumentsavailableindicator', 'cast': None},
            {'expr': 'step_down_option_for_room_rent_remarks', 'tgt': 'tarifflineremarks', 'cast': None},
            {'expr': 'tariff_master_upload', 'tgt': 'tariffmasteruploadedindicator', 'cast': None},
            {'expr': 'tariff_standardization', 'tgt': 'tariffstandardisedindicator', 'cast': None}
        ],
        'source_tag': 'pd_prop_sp_pv'
    }
] -%}
{%- set output_columns = ['discount_percentage', 'effective_date', 'expiry_date', 'negotiatedindicator', 'package_rate', 'roomcategory', 'service_description', 'tariff_rate', 'tarifftier', 'delayedsubmissiondiscountapplicableindicator', 'discountandloadingterms', 'discounttype', 'flatratebasisindicator', 'hospitalspecificbillitemcode', 'negotiationenddate', 'negotiationremarks', 'negotiationstartdate', 'packageacceptancedate', 'packagetype', 'stepdownapplicableindicator', 'surchargepercentage', 'tariffdocumentreference', 'tariffdocumentsavailableindicator', 'tarifflineremarks', 'tariffmasteruploadedindicator', 'tariffstandardisedindicator'] -%}
{%- set coalesce_rules = {
    'discount_percentage': ['t0'],
    'effective_date': ['t0'],
    'expiry_date': ['t0'],
    'negotiatedindicator': ['t0'],
    'package_rate': ['t0'],
    'roomcategory': ['t0'],
    'service_description': ['t0'],
    'tariff_rate': ['t0'],
    'tarifftier': ['t0'],
    'delayedsubmissiondiscountapplicableindicator': ['t1'],
    'discountandloadingterms': ['t1'],
    'discounttype': ['t1'],
    'flatratebasisindicator': ['t1'],
    'hospitalspecificbillitemcode': ['t1'],
    'negotiationenddate': ['t1'],
    'negotiationremarks': ['t1'],
    'negotiationstartdate': ['t1'],
    'packageacceptancedate': ['t1'],
    'packagetype': ['t1'],
    'stepdownapplicableindicator': ['t1'],
    'surchargepercentage': ['t1'],
    'tariffdocumentreference': ['t1'],
    'tariffdocumentsavailableindicator': ['t1'],
    'tarifflineremarks': ['t1'],
    'tariffmasteruploadedindicator': ['t1'],
    'tariffstandardisedindicator': ['t1']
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
