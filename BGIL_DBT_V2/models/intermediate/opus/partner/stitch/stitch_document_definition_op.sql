{{ config(materialized='view') }}
-- INTERMEDIATE STITCH for DOCUMENT_DEFINITION_OP (Opus Partner), DOCUMENT grain.
-- Plain SQL (sources / output_columns / coalesce_rules as in the old stitch views): no custom macro, no watermark.
--   * each source contributes its LATEST row per key (by ldts_column), read from the whole source every run;
--   * every key seen in any source is kept (all_keys), each source is LEFT JOINed on it;
--   * each output column = COALESCE over the aliases in coalesce_rules, in that order (first listed = top
--     priority = the old union / satfeed order);
--   * record_source = source TABLE NAME(S) only of the sources that have a row for the key;
--     load_datetime = max of their ldts (never current_timestamp). RECORD_SOURCE is not hashed in stg2.
-- Output feeds stg2_op__document_definition, the single source_model of sat_document_definition_op.
{%- set sources = [
    {
        'model': 'stg_op__bjaz_t_kyc_ocr',
        'alias': 't0',
        'key_expr': "upper(trim(field_type)) || ':' || trim(field_value) || '#' || upper(trim(image_type))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'category', 'tgt': 'document_category', 'cast': None},
            {'expr': 'file_number', 'tgt': 'document_reference_number', 'cast': None},
            {'expr': 'image_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'ocr_status', 'tgt': 'verificationstatus', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_OCR'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_poa_document',
        'alias': 't1',
        'key_expr': "upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,'')))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'document_category', 'tgt': 'document_category', 'cast': None},
            {'expr': 'doc_extension', 'tgt': 'documentformat', 'cast': None},
            {'expr': 'doc_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'status', 'tgt': 'document_status', 'cast': None},
            {'expr': 'docs_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'expiry_date', 'tgt': 'expiry_date', 'cast': None},
            {'expr': 'omni_doc_index', 'tgt': 'storage_reference', 'cast': None},
            {'expr': 'response_code', 'tgt': 'verificationstatus', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_POA_DOCUMENT'
    },
    {
        'model': 'stg_op__bjaz_t_kyc_poi_document',
        'alias': 't2',
        'key_expr': "upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,'')))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'expr': 'document_category', 'tgt': 'document_category', 'cast': None},
            {'expr': 'doc_extension', 'tgt': 'documentformat', 'cast': None},
            {'expr': 'doc_name', 'tgt': 'document_name', 'cast': None},
            {'expr': 'status', 'tgt': 'document_status', 'cast': None},
            {'expr': 'docs_type', 'tgt': 'document_type', 'cast': None},
            {'expr': 'expiry_date', 'tgt': 'expiry_date', 'cast': None},
            {'expr': 'omni_doc_index', 'tgt': 'storage_reference', 'cast': None},
            {'expr': 'response_code', 'tgt': 'verificationstatus', 'cast': None}
        ],
        'source_tag': 'BJAZ_T_KYC_POI_DOCUMENT'
    }
] -%}
{%- set output_columns = ['document_category', 'documentformat', 'document_name', 'document_reference_number', 'document_status', 'document_type', 'expiry_date', 'storage_reference', 'verificationstatus'] -%}
{%- set coalesce_rules = {
    'document_category': ['t0', 't1', 't2'],
    'documentformat': ['t1', 't2'],
    'document_name': ['t1', 't2'],
    'document_reference_number': ['t0'],
    'document_status': ['t1', 't2'],
    'document_type': ['t0', 't1', 't2'],
    'expiry_date': ['t1', 't2'],
    'storage_reference': ['t1', 't2'],
    'verificationstatus': ['t0', 't1', 't2']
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
