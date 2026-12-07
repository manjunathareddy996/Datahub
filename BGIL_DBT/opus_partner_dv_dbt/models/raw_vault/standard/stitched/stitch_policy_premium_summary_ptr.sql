{{ config(materialized='view') }}
-- depends_on: {{ ref('stg_partner__bjaz_t_kyc_incoming') }}
-- depends_on: {{ ref('stg_partner__bjaz_t_kyc_ocr') }}

-- Incremental stitch for SAT_POLICY_PREMIUM_SUMMARY (HUB_POLICY grain), OPUS PARTNER.
-- Replaces the former union of stg2_sat_bjaz_t_kyc_incoming__policy_premium_summary and
-- stg2_sat_bjaz_t_kyc_ocr__policy_premium_summary: ONE row per POLICY key per run.
-- key_column is the exact BK expression the old stg2s used, so POLICY_HKEY values do not change.
-- source_tag = the old stg2 RECORD_SOURCE. Coalesce priority: kyc_incoming (t0), then kyc_ocr (t1).
-- The macro reads the stg_ views by physical name, so the depends_on lines above give dbt the run order.

{%- set sources = [
    {
        'model': 'stg_partner__bjaz_t_kyc_incoming',
        'alias': 't0',
        'key_column': "case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'premium_amount', 'tgt': 'gross_premium'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_INCOMING'
    },
    {
        'model': 'stg_partner__bjaz_t_kyc_ocr',
        'alias': 't1',
        'key_column': "case when upper(trim(field_type)) like 'POLICY%' then trim(field_value) end",
        'ldts_column': 'inc_job_updated_at',
        'columns': [
            {'src': 'premium_amount', 'tgt': 'gross_premium'}
        ],
        'source_tag': 'OPUS_PARTNER_BJAZ_T_KYC_OCR'
    }
] -%}

{%- set output_columns = ['gross_premium'] -%}

{%- set coalesce_rules = {
    'gross_premium': ['t0', 't1']
} %}

{{ stitch_incremental(
    sources=sources,
    output_columns=output_columns,
    coalesce_rules=coalesce_rules,
    unique_key='parent_bk',
    target_sat='sat_policy_premium_summary'
) }}
