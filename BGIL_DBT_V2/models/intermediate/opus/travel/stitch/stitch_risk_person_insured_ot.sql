{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for RISK_PERSON_INSURED_OT (Opus Travel), RISK_OBJECT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_ot__risk_person_insured, the single source_model of sat_risk_person_insured_ot.
{%- set sources = [
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't0',
        'key_expr': "policy_ref || '|MEMBER1'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member1gender', 'tgt': 'gender', 'cast': None},
            {'expr': 'member1name', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member1desease', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'member1relation', 'tgt': 'relationship_to_proposer', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't1',
        'key_expr': "policy_ref || '|MEMBER2'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member2gender', 'tgt': 'gender', 'cast': None},
            {'expr': 'member2name', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member2desease', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'member2relation', 'tgt': 'relationship_to_proposer', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't2',
        'key_expr': "policy_ref || '|MEMBER3'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member3gender', 'tgt': 'gender', 'cast': None},
            {'expr': 'member3name', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member3desease', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'member3relation', 'tgt': 'relationship_to_proposer', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't3',
        'key_expr': "policy_ref || '|MEMBER4'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member4gender', 'tgt': 'gender', 'cast': None},
            {'expr': 'member4name', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member4desease', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'member4relation', 'tgt': 'relationship_to_proposer', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't4',
        'key_expr': "policy_ref || '|MEMBER5'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member5gender', 'tgt': 'gender', 'cast': None},
            {'expr': 'member5name', 'tgt': 'insured_member_name', 'cast': None},
            {'expr': 'member5desease', 'tgt': 'pre_existing_disease_description', 'cast': None},
            {'expr': 'member5relation', 'tgt': 'relationship_to_proposer', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't5',
        'key_expr': "policy_ref || '|member1'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member1dob', 'tgt': 'date_of_birth', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't6',
        'key_expr': "policy_ref || '|member2'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member2dob', 'tgt': 'date_of_birth', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't7',
        'key_expr': "policy_ref || '|member3'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member3dob', 'tgt': 'date_of_birth', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't8',
        'key_expr': "policy_ref || '|member4'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member4dob', 'tgt': 'date_of_birth', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    },
    {
        'model': 'stg_ot__bjaz_trv_loader_data',
        'alias': 't9',
        'key_expr': "policy_ref || '|member5'",
        'ldts_column': 'INC_JOB_UPDATED_AT',
        'columns': [
            {'expr': 'member5dob', 'tgt': 'date_of_birth', 'cast': None}
        ],
        'source_tag': 'BJAZ_TRV_LOADER_DATA'
    }
] -%}
{%- set output_columns = ['gender', 'insured_member_name', 'pre_existing_disease_description', 'relationship_to_proposer', 'date_of_birth'] -%}
{%- set coalesce_rules = {
    'gender': ['t0', 't1', 't2', 't3', 't4'],
    'insured_member_name': ['t0', 't1', 't2', 't3', 't4'],
    'pre_existing_disease_description': ['t0', 't1', 't2', 't3', 't4'],
    'relationship_to_proposer': ['t0', 't1', 't2', 't3', 't4'],
    'date_of_birth': ['t5', 't6', 't7', 't8', 't9']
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
