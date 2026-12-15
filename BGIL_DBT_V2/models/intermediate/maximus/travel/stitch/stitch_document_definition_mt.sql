{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for DOCUMENT_DEFINITION_MT (Maximus Travel), DOCUMENT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_mt__document_definition, the single source_model of sat_document_definition_mt.
{%- set sources = [
    {
        'model': 'resolved_mt__clm_clmd_clma_msp_msd_prop_pv',
        'alias': 't0',
        'key_expr': "nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_type_inward', 'tgt': 'document_type', 'cast': None},
            {'expr': 'coalesce(document_received_date, inward_date)', 'tgt': 'received_date', 'cast': None},
            {'expr': 'mode_of_inward', 'tgt': 'source_channel', 'cast': None},
            {'expr': 'courier_name', 'tgt': 'courier_name', 'cast': None},
            {'expr': 'document_details', 'tgt': 'document_details_text', 'cast': None},
            {'expr': 'pod_number', 'tgt': 'proof_of_delivery_number', 'cast': None},
            {'expr': 'sender_name', 'tgt': 'sender_name', 'cast': None},
            {'expr': 'special_enclosures_details', 'tgt': 'special_enclosures_details', 'cast': None},
            {'expr': 'special_enclosures_flag', 'tgt': 'special_enclosures_indicator', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_MULTI_SET_PROPERTY_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmap_pv',
        'alias': 't1',
        'key_expr': "nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_type_inward', 'tgt': 'document_type', 'cast': None},
            {'expr': 'coalesce(document_received_date, inward_date)', 'tgt': 'received_date', 'cast': None},
            {'expr': 'coalesce(mode_of_document_inward, mode_of_inward)', 'tgt': 'source_channel', 'cast': None},
            {'expr': 'courier_name', 'tgt': 'courier_name', 'cast': None},
            {'expr': 'document_details', 'tgt': 'document_details_text', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_ATTRIBUTE_PROPERTIES_PIVOT_VW'
    },
    {
        'model': 'resolved_mt__clm_clmd_clmcov_msd_prop_pv',
        'alias': 't2',
        'key_expr': "nullif(trim(case when nullif(trim(inward_number),'') is not null then 'INWARD:' || nullif(trim(inward_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_details', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type_inward', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_received_date', 'tgt': 'received_date', 'cast': None},
            {'expr': 'mode_of_inward', 'tgt': 'source_channel', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_CLAIM_COVER_MULTI_SET_DETAIL_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__clm_clmd_doc',
        'alias': 't3',
        'key_expr': "nullif(trim(case when nullif(trim(document_id),'') is not null then 'DOC:' || nullif(trim(document_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_generation_date', 'tgt': 'issue_date', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_CLM_VW_DATA_CLAIM_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg_mt__uwr_pol_doc',
        'alias': 't4',
        'key_expr': "nullif(trim(case when nullif(trim(document_id),'') is not null then 'DOC:' || nullif(trim(document_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_generation_date', 'tgt': 'issue_date', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg_mt__uwr_pol_ins_doc',
        'alias': 't5',
        'key_expr': "nullif(trim(case when nullif(trim(document_id),'') is not null then 'DOC:' || nullif(trim(document_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_generation_date', 'tgt': 'issue_date', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_DOCUMENT_DETAILS'
    },
    {
        'model': 'stg_mt__uwr_pol_ins_mbr_document_detail',
        'alias': 't6',
        'key_expr': "nullif(trim(case when nullif(trim(document_id),'') is not null then 'DOC:' || nullif(trim(document_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_generation_date', 'tgt': 'issue_date', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_INSURED_DETAILS_MEMBER_DETAILS_DOCUMENT_DETAIL'
    },
    {
        'model': 'resolved_mt__uwr_pol_polp_sp_pv',
        'alias': 't7',
        'key_expr': "nullif(trim(case when nullif(trim(coi_number),'') is not null then 'COI:' || nullif(trim(coi_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coi_number', 'tgt': 'document_reference_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_POLICY_PROPERTY_SIMPLE_PROPERTY_PIVOT_VW'
    },
    {
        'model': 'stg_mt__uwr_pol_prp_document_detail',
        'alias': 't8',
        'key_expr': "nullif(trim(case when nullif(trim(document_id),'') is not null then 'DOC:' || nullif(trim(document_id), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'document_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'document_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'document_generation_date', 'tgt': 'issue_date', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_POLICY_DETAILS_PROPOSER_DETAILS_DOCUMENT_DETAIL'
    },
    {
        'model': 'resolved_mt__uwr_qpd_polp_rl_pv',
        'alias': 't9',
        'key_expr': "nullif(trim(case when nullif(trim(coi_number),'') is not null then 'COI:' || nullif(trim(coi_number), '') end),'')",
        'ldts_column': 'REC_REFRESH_AT',
        'columns': [
            {'expr': 'coi_number', 'tgt': 'document_reference_number', 'cast': None}
        ],
        'source_tag': 'NONHLTH_TRV_UWR_VW_DATA_QUOTE_PARAM_DETAILS_POLICY_PROPERTY_RULE_LIST_PIVOT_VW'
    }
] -%}
{%- set output_columns = ['courier_name', 'document_details_text', 'document_name', 'document_reference_number', 'document_type', 'issue_date', 'proof_of_delivery_number', 'received_date', 'sender_name', 'source_channel', 'special_enclosures_details', 'special_enclosures_indicator'] -%}
{%- set coalesce_rules = {
    'courier_name': ['t0', 't1'],
    'document_details_text': ['t0', 't1'],
    'document_name': ['t2', 't3', 't4', 't5', 't6', 't8'],
    'document_reference_number': ['t7', 't9'],
    'document_type': ['t0', 't1', 't2', 't3', 't4', 't5', 't6', 't8'],
    'issue_date': ['t3', 't4', 't5', 't6', 't8'],
    'proof_of_delivery_number': ['t0'],
    'received_date': ['t0', 't1', 't2'],
    'sender_name': ['t0'],
    'source_channel': ['t0', 't1', 't2'],
    'special_enclosures_details': ['t0'],
    'special_enclosures_indicator': ['t0']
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
