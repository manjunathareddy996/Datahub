{{ config(materialized='view') }}
-- PARTNER+KYC STANDARD-MODEL stitch view for SAT_DOCUMENT_DEFINITION (HUB_DOCUMENT grain).
-- 3 table(s) contributing at this grain. Uses the stitch_incremental macro.
-- Replaces the UNION of stg2_sat_bjaz_t_kyc_ocr__document_definition,
-- stg2_sat_bjaz_t_kyc_poa_document__document_definition and
-- stg2_sat_bjaz_t_kyc_poi_document__document_definition in sat_document_definition: ONE row per document key.
-- key_column = the exact PARENT_BK expression those stg2s used, so DOCUMENT_HKEY values do not change.
-- Each source maps only the columns its table really carries (null-padded columns left out).
-- POA and POI share the same key shape (docs_type:docs_number), so a document present in both is
-- now merged into one row instead of one load overwriting the other.
-- Coalesce priority per column = t0 OCR -> t1 POA -> t2 POI (same order as the old union).
{%- set sources = [
    {
        'model': 'stg_partner__bjaz_t_kyc_ocr',
        'alias': 't0',
        'key_column': "upper(trim(field_type)) || ':' || trim(field_value) || '#' || upper(trim(image_type))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'category', 'tgt': 'document_category'},
            {'src': 'file_number', 'tgt': 'document_reference_number'},
            {'src': 'image_type', 'tgt': 'document_type'},
            {'src': 'ocr_status', 'tgt': 'verificationstatus'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_OCR'
    },
    {
        'model': 'stg_partner__bjaz_t_kyc_poa_document',
        'alias': 't1',
        'key_column': "upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,'')))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'document_category', 'tgt': 'document_category'},
            {'src': 'doc_extension', 'tgt': 'documentformat'},
            {'src': 'doc_name', 'tgt': 'document_name'},
            {'src': 'status', 'tgt': 'document_status'},
            {'src': 'docs_type', 'tgt': 'document_type'},
            {'src': 'expiry_date', 'tgt': 'expiry_date'},
            {'src': 'omni_doc_index', 'tgt': 'storage_reference'},
            {'src': 'response_code', 'tgt': 'verificationstatus'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_POA_DOCUMENT'
    },
    {
        'model': 'stg_partner__bjaz_t_kyc_poi_document',
        'alias': 't2',
        'key_column': "upper(trim(coalesce(docs_type,''))) || ':' || upper(trim(coalesce(docs_number,'')))",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'document_category', 'tgt': 'document_category'},
            {'src': 'doc_extension', 'tgt': 'documentformat'},
            {'src': 'doc_name', 'tgt': 'document_name'},
            {'src': 'status', 'tgt': 'document_status'},
            {'src': 'docs_type', 'tgt': 'document_type'},
            {'src': 'expiry_date', 'tgt': 'expiry_date'},
            {'src': 'omni_doc_index', 'tgt': 'storage_reference'},
            {'src': 'response_code', 'tgt': 'verificationstatus'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_POI_DOCUMENT'
    }
] -%}
{%- set output_columns = ['document_category', 'documentformat', 'document_name', 'document_reference_number', 'document_status', 'document_type', 'expiry_date', 'storage_reference', 'verificationstatus'] -%}
{%- set coalesce_rules = {
    'document_category':         ['t0', 't1', 't2'],
    'documentformat':            ['t1', 't2'],
    'document_name':             ['t1', 't2'],
    'document_reference_number': ['t0'],
    'document_status':           ['t1', 't2'],
    'document_type':             ['t0', 't1', 't2'],
    'expiry_date':               ['t1', 't2'],
    'storage_reference':         ['t1', 't2'],
    'verificationstatus':        ['t0', 't1', 't2']
} %}
{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_document_definition'
) }}
